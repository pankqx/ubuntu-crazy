#!/usr/bin/env python3
"""SENTINEL: OVERCLOCK's AI core.

It talks to two local "brains" through the same OpenAI-compatible API:

  fast brain  Ollama on 127.0.0.1:11434 (a small Qwen that fits the GTX 1650)
  deep brain  llama-server on 127.0.0.1:8090 (Qwen3.6-35B-A3B, started on
              demand with `roamsa-deep start`, experts kept in system RAM)

Nothing ever leaves the laptop: any URL that is not localhost is refused.

Every mode prints JSON lines on stdout:
  {"delta": "..."}          streamed text
  {"thinking": true}        the model is reasoning (deep brain)
  {"done": true, ...}       the final result (mode-specific fields)
  {"error": "..."}          something went wrong

    sentinel.py status
    sentinel.py ask --mode chat     [--brain fast|deep] [--history JSON] TEXT
    sentinel.py ask --mode explain  TEXT
    sentinel.py ask --mode command  TEXT        -> {"command","why","risk"}
    sentinel.py ask --mode ops                  -> {"line","level"}
    sentinel.py ask --mode brief
    sentinel.py ask --mode summarize PATH
    sentinel.py judge CMD                       -> {"risk"} (local rules, no model)
"""
import argparse
import json
import mimetypes
import os
import re
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request

FAST = "http://127.0.0.1:11434"
DEEP = "http://127.0.0.1:8090"
# never route local requests through an HTTP proxy
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def emit(obj):
    sys.stdout.write(json.dumps(obj, ensure_ascii=False) + "\n")
    sys.stdout.flush()


def local_only(url):
    host = urllib.parse.urlparse(url).hostname or ""
    if host not in ("127.0.0.1", "localhost", "::1"):
        raise SystemExit(emit({"error": f"refusing non-local brain {host!r}: Sentinel stays offline"}))
    return url.rstrip("/")


def get_json(url, timeout=2.5):
    try:
        with OPENER.open(url, timeout=timeout) as r:
            return json.loads(r.read().decode())
    except (urllib.error.URLError, OSError, ValueError):
        return None


# ── brains ──────────────────────────────────────────────────────────────────
def ollama_models(base):
    d = get_json(base + "/api/tags")
    if not d:
        return None
    return [{"name": m.get("name", ""), "size": m.get("size", 0)} for m in d.get("models", [])]


def pick_model(models, wanted=""):
    """Prefer a chat Qwen that fits a 4 GB GPU; fall back to whatever exists."""
    names = [m["name"] for m in models]
    if wanted and wanted in names:
        return wanted
    usable = [m for m in models if not re.search(r"embed|bge|nomic|minilm|rerank|vision|llava", m["name"], re.I)]
    if not usable:
        return ""

    def score(m):
        n, gb = m["name"].lower(), m["size"] / 1e9
        s = 0
        if "qwen" in n:
            s += 50
        if re.search(r"qwen3|qwen2\.5", n):
            s += 20
        if "coder" in n:
            s -= 8          # coder models are fine but stiffer at conversation
        if gb <= 4.6:
            s += 30 + gb * 4  # the biggest that still fits in VRAM
        else:
            s -= gb
        return s
    return max(usable, key=score)["name"]


def deep_status(base):
    h = get_json(base + "/health", timeout=1.5)
    if not h or h.get("status") != "ok":
        return {"online": False, "model": ""}
    models = get_json(base + "/v1/models", timeout=1.5) or {}
    data = models.get("data") or [{}]
    return {"online": True, "model": os.path.basename(data[0].get("id", "deep"))}


def status(args):
    fast = local_only(args.fast)
    deep = local_only(args.deep)
    models = ollama_models(fast)
    out = {"fast": {"online": models is not None, "model": pick_model(models or [], args.model), "models": [m["name"] for m in models or []]},
           "deep": deep_status(deep)}
    emit(out)


def stream_chat(base, model, messages, max_tokens=600, temperature=0.6, json_mode=False, think=True):
    """POST /v1/chat/completions with stream=true; yield ("text"|"think", chunk)."""
    body = {"model": model or "local", "messages": messages, "stream": True,
            "temperature": temperature, "max_tokens": max_tokens}
    if json_mode:
        body["response_format"] = {"type": "json_object"}
    if not think:
        # Qwen3.x: skip the hidden reasoning for quick jobs (ignored elsewhere)
        body["chat_template_kwargs"] = {"enable_thinking": False}
        body["reasoning_effort"] = "none"
    req = urllib.request.Request(base + "/v1/chat/completions", data=json.dumps(body).encode(),
                                 headers={"Content-Type": "application/json"})
    with OPENER.open(req, timeout=300) as r:
        for raw in r:
            line = raw.decode("utf-8", "replace").strip()
            if not line.startswith("data:"):
                continue
            payload = line[5:].strip()
            if payload == "[DONE]":
                break
            try:
                d = json.loads(payload)
            except ValueError:
                continue
            for ch in d.get("choices", []):
                delta = ch.get("delta", {})
                if delta.get("reasoning_content") or delta.get("reasoning"):
                    yield "think", ""
                if delta.get("content"):
                    yield "text", delta["content"]


# ── prompts ─────────────────────────────────────────────────────────────────
PERSONA = (
    "You are SENTINEL, the AI core of OVERCLOCK, the desktop K S Pankaj designed and built on Ubuntu "
    "(Hyprland + Quickshell). You run fully offline on his own laptop. Talk like a calm, sharp ship's "
    "computer: short, precise, plain words, a little dry wit, never cheesy. Address him as Pankaj when it "
    "fits. Put terminal commands in fenced code blocks and never claim you ran anything yourself. "
    "If you are not sure, say so."
)

MODES = {
    "chat": {"sys": PERSONA, "tokens": 900, "temp": 0.6, "think": True},
    "explain": {"sys": PERSONA + " Explain what Pankaj points at in 3 to 6 short sentences: what it is, whether "
                "it looks normal right now, and what to do about it if anything. For a process, name the program it "
                "belongs to and say whether it is safe to end.", "tokens": 400, "temp": 0.3, "think": False},
    "command": {"sys": "You turn a request into ONE bash command line for Ubuntu 26.04 with a Hyprland desktop "
                "(apt, systemd, pipewire, NetworkManager). Answer with JSON only: "
                "{\"command\": \"...\", \"why\": \"one short sentence\", \"risk\": \"safe\"|\"careful\"|\"dangerous\"}. "
                "careful = changes files or settings, or needs sudo. dangerous = deletes data, touches disks, "
                "partitions or boot, or is hard to undo. If it cannot be done safely in one line, set command to "
                "an empty string and say why.", "tokens": 300, "temp": 0.2, "think": False, "json": True},
    "ops": {"sys": "You watch this laptop for its owner. From the system snapshot and recent log lines, write ONE "
            "status line for a heads-up display: at most 26 words, specific (name the process or the number). "
            "Answer with JSON only: {\"line\": \"...\", \"level\": \"ok\"|\"warn\"|\"alert\"}. Use alert only for "
            "real trouble (CPU above 90°C, memory above 92%, a disk above 95%, repeated errors).",
            "tokens": 160, "temp": 0.4, "think": False, "json": True},
    "brief": {"sys": PERSONA + " Write a two or three sentence welcome briefing for Pankaj as he logs in: greet him "
              "for the time of day, one line on the machine's health from the snapshot, and one useful nudge. "
              "No lists, no headings.", "tokens": 200, "temp": 0.7, "think": False},
    "summarize": {"sys": PERSONA + " Summarise the file for a busy developer: what it is, the key points, anything "
                  "odd or risky. Use 4 to 7 short lines starting with '- '.", "tokens": 450, "temp": 0.3, "think": False},
}

DANGER = [
    r"\brm\s+(-[a-z]*r[a-z]*f|-[a-z]*f[a-z]*r)\b", r"\bmkfs", r"\bdd\b.*\bof=", r"\bwipefs\b", r"\bfdisk\b|\bparted\b",
    r">\s*/dev/(sd|nvme|mmcblk)", r":\(\)\s*\{", r"\bchmod\s+-R\s+777\s+/", r"\bchown\s+-R\b.*\s/(\s|$)",
    r"\bshred\b", r"\bupdate-grub\b|\bgrub-install\b", r"\bapt(-get)?\s+(remove|purge|autoremove)\b.*(-y|--yes)",
]
CAREFUL = [r"\bsudo\b", r"\brm\b", r"\bmv\b", r"\bsystemctl\s+(stop|disable|mask|restart)", r"\bkill(all)?\b", r"\bapt(-get)?\b",
           r">\s*\S", r"\bsed\s+-i\b", r"\bchmod\b|\bchown\b", r"\bgit\s+(push|reset|clean)"]


def judge(cmd, claimed):
    """Never trust the model's own risk label to be low enough."""
    order = ["safe", "careful", "dangerous"]
    level = claimed if claimed in order else "careful"
    if any(re.search(p, cmd) for p in DANGER):
        level = "dangerous"
    elif any(re.search(p, cmd) for p in CAREFUL) and level == "safe":
        level = "careful"
    return level


def first_json(text):
    m = re.search(r"\{.*\}", text, re.S)
    if not m:
        return {}
    try:
        return json.loads(m.group(0))
    except ValueError:
        return {}


def read_file(path, limit=12000):
    try:
        st = os.stat(path)
    except OSError as e:
        return f"(cannot read {path}: {e.strerror})"
    if os.path.isdir(path):
        try:
            items = sorted(os.listdir(path))
        except OSError:
            items = []
        return f"Directory {path} with {len(items)} entries:\n" + "\n".join(items[:200])
    kind = mimetypes.guess_type(path)[0] or ""
    try:
        with open(path, "rb") as f:
            head = f.read(limit)
    except OSError as e:
        return f"(cannot read {path}: {e.strerror})"
    if b"\0" in head[:4096]:
        try:
            desc = subprocess.run(["file", "-b", path], capture_output=True, text=True, timeout=5).stdout.strip()
        except (OSError, subprocess.SubprocessError):
            desc = kind or "binary data"
        return f"Binary file {path}, {st.st_size} bytes: {desc}"
    text = head.decode("utf-8", "replace")
    more = "" if st.st_size <= limit else f"\n[... {st.st_size - limit} more bytes not shown]"
    return f"File {path} ({st.st_size} bytes, {kind or 'text'}):\n{text}{more}"


def rules_ops(snap):
    """The heads-up line when no brain is online: plain thresholds."""
    temps = snap.get("temps") or {}
    cpu_t = temps.get("cpu") or 0
    mem = (snap.get("mem") or {}).get("pct", 0)
    cpu = snap.get("cpu", 0)
    disks = snap.get("disks") or []
    full = [d for d in disks if d.get("pct", 0) > 0.95]
    top = (snap.get("top") or [{}])[0]
    errs = [l for l in snap.get("log", []) if l.get("prio", 6) <= 3]
    if cpu_t > 90:
        return {"line": f"CPU at {round(cpu_t)}°C. Check the fans and what is running hot.", "level": "alert"}
    if mem > 0.92:
        return {"line": f"Memory at {round(mem * 100)}%. {top.get('name', 'Something')} may be the culprit.", "level": "alert"}
    if full:
        return {"line": f"{full[0].get('mount')} is {round(full[0]['pct'] * 100)}% full.", "level": "alert"}
    if len(errs) >= 3:
        return {"line": f"{len(errs)} errors in the log, latest from {errs[-1].get('ident')}.", "level": "warn"}
    if cpu > 0.8 and top.get("name"):
        return {"line": f"CPU busy at {round(cpu * 100)}%, mostly {top['name']}.", "level": "warn"}
    return {"line": f"All quiet. CPU {round(cpu * 100)}%, memory {round(mem * 100)}%, {round(cpu_t)}°C.", "level": "ok"}


def ask(args):
    mode = MODES.get(args.mode)
    if not mode:
        return emit({"error": f"unknown mode {args.mode}"})
    fast, deep = local_only(args.fast), local_only(args.deep)
    snap = {}
    if args.snapshot:
        try:
            snap = json.loads(args.snapshot)
        except ValueError:
            snap = {}

    # choose a brain: the deep one only when asked for and actually up
    base, model, brain = fast, args.model, "fast"
    if args.brain == "deep":
        ds = deep_status(deep)
        if ds["online"]:
            base, model, brain = deep, ds["model"], "deep"
    if brain == "fast":
        models = ollama_models(fast)
        model = pick_model(models or [], args.model) if models is not None else ""
        if not model:
            if args.mode == "ops":
                return emit(dict(rules_ops(snap), done=True, brain="rules"))
            return emit({"error": "No brain online. Start Ollama (systemctl start ollama) and pull a model, "
                                  "e.g. ollama pull qwen2.5:3b"})

    text = " ".join(args.text).strip()
    messages = [{"role": "system", "content": mode["sys"]}]
    if snap and args.mode in ("chat", "explain", "ops", "brief"):
        messages.append({"role": "system", "content": "Live system snapshot (JSON): " + json.dumps(snap)[:6000]})
    if args.mode == "chat" and args.history:
        try:
            for m in json.loads(args.history)[-12:]:
                if m.get("role") in ("user", "assistant") and m.get("content"):
                    messages.append({"role": m["role"], "content": str(m["content"])[:4000]})
        except ValueError:
            pass
    if args.mode == "summarize":
        text = read_file(text)
    elif args.mode == "ops":
        text = "Write the status line now."
    elif args.mode == "brief":
        text = "Pankaj just logged in. Local time: " + (args.time or "unknown") + "."
    if not text:
        return emit({"error": "nothing to ask"})
    messages.append({"role": "user", "content": text})

    out = []
    thinking = False
    try:
        for kind, chunk in stream_chat(base, model, messages, mode["tokens"], mode["temp"],
                                       mode.get("json", False), mode["think"] and brain == "deep"):
            if kind == "think":
                if not thinking:
                    thinking = True
                    emit({"thinking": True})
                continue
            out.append(chunk)
            if not mode.get("json"):
                emit({"delta": chunk})
    except (urllib.error.URLError, OSError) as e:
        if args.mode == "ops":
            return emit(dict(rules_ops(snap), done=True, brain="rules"))
        return emit({"error": f"{brain} brain did not answer: {getattr(e, 'reason', e)}"})

    full = re.sub(r"<think>.*?</think>", "", "".join(out), flags=re.S).strip()
    result = {"done": True, "brain": brain, "model": model, "text": full}
    if args.mode == "command":
        j = first_json(full)
        cmd = str(j.get("command", "")).strip()
        result.update(command=cmd, why=str(j.get("why", "")).strip(), risk=judge(cmd, j.get("risk")) if cmd else "safe")
    elif args.mode == "ops":
        j = first_json(full)
        line = str(j.get("line", "")).strip()
        if not line:
            j = rules_ops(snap)
            line = j["line"]
        result.update(line=line[:220], level=j.get("level") if j.get("level") in ("ok", "warn", "alert") else "ok")
    emit(result)


def main():
    ap = argparse.ArgumentParser(description="Sentinel, OVERCLOCK's local AI core")
    ap.add_argument("--fast", default=FAST)
    ap.add_argument("--deep", default=DEEP)
    ap.add_argument("--model", default="", help="Ollama model to use (empty: pick one)")
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("status")
    j = sub.add_parser("judge")
    j.add_argument("text", nargs="*")
    a = sub.add_parser("ask")
    a.add_argument("--mode", default="chat", choices=sorted(MODES))
    a.add_argument("--brain", default="fast", choices=["fast", "deep"])
    a.add_argument("--history", default="")
    a.add_argument("--snapshot", default="")
    a.add_argument("--time", default="")
    a.add_argument("text", nargs="*")
    args = ap.parse_args()
    if args.cmd == "status":
        status(args)
    elif args.cmd == "judge":
        emit({"done": True, "risk": judge(" ".join(args.text), "safe")})
    else:
        ask(args)


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, BrokenPipeError):
        # the shell stopped listening (closed console, "stop" pressed)
        try:
            sys.stdout = open(os.devnull, "w")
        except OSError:
            pass
