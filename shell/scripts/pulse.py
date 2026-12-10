#!/usr/bin/env python3
"""roamsa-pulse backend — streams system vitals as JSON lines.

    pulse.py stream   one line per second: CPU, cores, RAM, swap, GPUs,
                      temps, disks, network, load, uptime
    pulse.py procs    one line every 2 s: the busiest processes

Only reads /proc and /sys (plus NVIDIA's NVML library when the GPU is already
awake). It never wakes a sleeping NVIDIA GPU just to measure it: on an Optimus
laptop like the Dell G15 that would quietly drain the battery.
"""
import ctypes
import json
import os
import pwd
import sys
import time

CLK = os.sysconf("SC_CLK_TCK")
PAGE = os.sysconf("SC_PAGE_SIZE")
NCPU = os.cpu_count() or 1


def read(path, default=""):
    try:
        with open(path) as f:
            return f.read()
    except OSError:
        return default


def emit(obj):
    sys.stdout.write(json.dumps(obj, separators=(",", ":")) + "\n")
    sys.stdout.flush()


# ── CPU ─────────────────────────────────────────────────────────────────────
def cpu_times():
    out = []
    for line in read("/proc/stat").splitlines():
        if not line.startswith("cpu"):
            break
        parts = line.split()
        vals = list(map(int, parts[1:]))
        idle = vals[3] + (vals[4] if len(vals) > 4 else 0)
        out.append((sum(vals), idle))
    return out  # [total, cpu0, cpu1...]


def cpu_freq_mhz():
    freqs = []
    base = "/sys/devices/system/cpu"
    for i in range(NCPU):
        v = read(f"{base}/cpu{i}/cpufreq/scaling_cur_freq").strip()
        if v.isdigit():
            freqs.append(int(v) / 1000)
    return round(sum(freqs) / len(freqs)) if freqs else None


def cpu_model():
    for line in read("/proc/cpuinfo").splitlines():
        if line.startswith("model name"):
            return line.split(":", 1)[1].strip()
    return "CPU"


# ── memory ──────────────────────────────────────────────────────────────────
def meminfo():
    m = {}
    for line in read("/proc/meminfo").splitlines():
        k, _, v = line.partition(":")
        m[k] = int(v.split()[0]) * 1024 if v.strip() else 0
    total = m.get("MemTotal", 1)
    avail = m.get("MemAvailable", 0)
    stotal = m.get("SwapTotal", 0)
    sfree = m.get("SwapFree", 0)
    return {
        "total": total, "used": total - avail, "pct": (total - avail) / total,
        "cached": m.get("Cached", 0) + m.get("Buffers", 0),
        "swapTotal": stotal, "swapUsed": stotal - sfree,
        "swapPct": (stotal - sfree) / stotal if stotal else 0,
    }


# ── temperatures ────────────────────────────────────────────────────────────
def temps():
    out = {}
    hw = "/sys/class/hwmon"
    try:
        entries = os.listdir(hw)
    except OSError:
        entries = []
    for h in entries:
        name = read(f"{hw}/{h}/name").strip()
        t = read(f"{hw}/{h}/temp1_input").strip()
        if not t.lstrip("-").isdigit():
            continue
        c = int(t) / 1000
        if name in ("coretemp", "k10temp", "zenpower") and "cpu" not in out:
            out["cpu"] = c
        elif name == "nvme" and "nvme" not in out:
            out["nvme"] = c
        elif name in ("acpitz",) and "board" not in out:
            out["board"] = c
    return out


# ── GPUs ────────────────────────────────────────────────────────────────────
def find_gpus():
    gpus = []
    base = "/sys/bus/pci/devices"
    try:
        devs = os.listdir(base)
    except OSError:
        return gpus
    for d in devs:
        cls = read(f"{base}/{d}/class").strip()
        if not cls.startswith("0x03"):
            continue
        vendor = read(f"{base}/{d}/vendor").strip()
        gpus.append({"slot": d, "vendor": {"0x10de": "nvidia", "0x8086": "intel", "0x1002": "amd"}.get(vendor, vendor)})
    return gpus


class Nvml:
    """Tiny NVML binding (no pip packages needed)."""

    class Util(ctypes.Structure):
        _fields_ = [("gpu", ctypes.c_uint), ("memory", ctypes.c_uint)]

    class Mem(ctypes.Structure):
        _fields_ = [("total", ctypes.c_ulonglong), ("free", ctypes.c_ulonglong), ("used", ctypes.c_ulonglong)]

    def __init__(self):
        self.lib = None
        for name in ("libnvidia-ml.so.1", "libnvidia-ml.so"):
            try:
                self.lib = ctypes.CDLL(name)
                break
            except OSError:
                continue

    def query(self):
        if not self.lib:
            return None
        lib = self.lib
        if lib.nvmlInit_v2() != 0:
            return None
        try:
            h = ctypes.c_void_p()
            if lib.nvmlDeviceGetHandleByIndex_v2(0, ctypes.byref(h)) != 0:
                return None
            name = ctypes.create_string_buffer(96)
            lib.nvmlDeviceGetName(h, name, 96)
            util, mem = self.Util(), self.Mem()
            temp, power, clock = ctypes.c_uint(), ctypes.c_uint(), ctypes.c_uint()
            lib.nvmlDeviceGetUtilizationRates(h, ctypes.byref(util))
            lib.nvmlDeviceGetMemoryInfo(h, ctypes.byref(mem))
            lib.nvmlDeviceGetTemperature(h, 0, ctypes.byref(temp))
            lib.nvmlDeviceGetPowerUsage(h, ctypes.byref(power))
            lib.nvmlDeviceGetClockInfo(h, 0, ctypes.byref(clock))
            return {
                "name": name.value.decode(errors="replace").replace("NVIDIA GeForce ", ""),
                "util": util.gpu / 100, "memUsed": mem.used, "memTotal": mem.total,
                "temp": temp.value, "power": power.value / 1000, "clock": clock.value,
            }
        finally:
            lib.nvmlShutdown()


NVML = Nvml()


def gpu_state(gpus):
    out = []
    for g in gpus:
        base = f"/sys/bus/pci/devices/{g['slot']}"
        if g["vendor"] == "nvidia":
            status = read(f"{base}/power/runtime_status").strip() or "active"
            entry = {"vendor": "nvidia", "name": "NVIDIA GPU", "awake": status == "active"}
            if status == "active":
                q = NVML.query()
                if q:
                    entry.update(q)
            else:
                entry["util"] = 0
            out.append(entry)
        elif g["vendor"] == "intel":
            entry = {"vendor": "intel", "name": "Intel Graphics", "awake": True}
            for card in sorted(os.listdir("/sys/class/drm")) if os.path.isdir("/sys/class/drm") else []:
                if "-" in card or not card.startswith("card"):
                    continue
                dev = os.path.realpath(f"/sys/class/drm/{card}/device")
                if not dev.endswith(g["slot"]):
                    continue
                cur = read(f"/sys/class/drm/{card}/gt_cur_freq_mhz").strip()
                mx = read(f"/sys/class/drm/{card}/gt_max_freq_mhz").strip()
                if cur.isdigit() and mx.isdigit() and int(mx):
                    entry["clock"] = int(cur)
                    entry["util"] = min(1.0, int(cur) / int(mx))
            out.append(entry)
        else:
            out.append({"vendor": g["vendor"], "name": "GPU", "awake": True})
    return out


# ── disks ───────────────────────────────────────────────────────────────────
REAL_FS = {"ext4", "ext3", "btrfs", "xfs", "vfat", "exfat", "ntfs", "ntfs3", "fuseblk", "f2fs", "zfs"}


def mounts():
    seen, out = set(), []
    for line in read("/proc/mounts").splitlines():
        dev, mnt, fs = line.split()[:3]
        if fs not in REAL_FS or dev in seen or mnt.startswith(("/snap", "/boot/efi")):
            continue
        seen.add(dev)
        mnt = mnt.replace("\\040", " ")
        try:
            st = os.statvfs(mnt)
        except OSError:
            continue
        total = st.f_blocks * st.f_frsize
        free = st.f_bavail * st.f_frsize
        if total == 0:
            continue
        out.append({"dev": dev, "mount": mnt, "fs": fs, "total": total,
                    "used": total - free, "pct": (total - free) / total})
    return out


def diskstats():
    out = {}
    for line in read("/proc/diskstats").splitlines():
        p = line.split()
        if len(p) < 10:
            continue
        name = p[2]
        if name.startswith(("loop", "ram", "zram", "dm-")):
            continue
        out[name] = (int(p[5]) * 512, int(p[9]) * 512)
    return out


# ── network ─────────────────────────────────────────────────────────────────
def netdev():
    rx = tx = 0
    for line in read("/proc/net/dev").splitlines()[2:]:
        name, _, rest = line.partition(":")
        name = name.strip()
        if name == "lo" or name.startswith(("veth", "docker", "br-", "virbr")):
            continue
        v = rest.split()
        rx += int(v[0])
        tx += int(v[8])
    return rx, tx


# ── modes ───────────────────────────────────────────────────────────────────
def stream():
    gpus = find_gpus()
    model = cpu_model()
    prev_cpu = cpu_times()
    prev_net = netdev()
    prev_disk = diskstats()
    prev_t = time.monotonic()
    tick = 0
    disk_cache = mounts()
    while True:
        time.sleep(1)
        now = time.monotonic()
        dt = max(0.001, now - prev_t)
        cur = cpu_times()
        usage = []
        for (t1, i1), (t0, i0) in zip(cur, prev_cpu):
            dtot = t1 - t0
            usage.append(0 if dtot <= 0 else max(0.0, min(1.0, 1 - (i1 - i0) / dtot)))
        prev_cpu = cur

        rx, tx = netdev()
        net = {"rx": max(0, (rx - prev_net[0]) / dt), "tx": max(0, (tx - prev_net[1]) / dt),
               "rxTotal": rx, "txTotal": tx}
        prev_net = (rx, tx)

        ds = diskstats()
        rd = sum(max(0, ds[k][0] - prev_disk.get(k, ds[k])[0]) for k in ds) / dt
        wr = sum(max(0, ds[k][1] - prev_disk.get(k, ds[k])[1]) for k in ds) / dt
        prev_disk = ds
        prev_t = now

        if tick % 10 == 0:
            disk_cache = mounts()
        # the NVIDIA query costs ~10 ms, so every 2 s is plenty
        gpu = gpu_state(gpus) if tick % 2 == 0 or tick < 2 else None
        tick += 1

        load = read("/proc/loadavg").split()[:3]
        emit({
            "cpu": usage[0] if usage else 0, "cores": usage[1:], "cpuModel": model,
            "freq": cpu_freq_mhz(), "mem": meminfo(), "temps": temps(),
            "gpus": gpu, "disks": disk_cache, "io": {"read": rd, "write": wr},
            "net": net, "load": [float(x) for x in load],
            "uptime": float(read("/proc/uptime", "0").split()[0]),
        })


def procs():
    users = {}

    def user(uid):
        if uid not in users:
            try:
                users[uid] = pwd.getpwuid(uid).pw_name
            except KeyError:
                users[uid] = str(uid)
        return users[uid]

    prev, prev_total = {}, cpu_times()[0][0]
    me = os.getuid()
    mem_total = meminfo()["total"]
    first = True
    while True:
        total = cpu_times()[0][0]
        dtotal = max(1, total - prev_total)
        prev_total = total
        rows, cur = [], {}
        for pid in os.listdir("/proc"):
            if not pid.isdigit():
                continue
            stat = read(f"/proc/{pid}/stat")
            if not stat:
                continue
            try:
                lp, rp = stat.index("("), stat.rindex(")")
                name = stat[lp + 1:rp]
                f = stat[rp + 2:].split()
                state, ticks = f[0], int(f[11]) + int(f[12])
                threads, rss = int(f[17]), int(f[21]) * PAGE
                uid = os.stat(f"/proc/{pid}").st_uid
            except (ValueError, IndexError, OSError):
                continue
            cur[pid] = ticks
            d = ticks - prev.get(pid, ticks)
            cmd = read(f"/proc/{pid}/cmdline").replace("\0", " ").strip()
            rows.append({
                "pid": int(pid), "name": name, "user": user(uid), "mine": uid == me,
                "cpu": 0 if first else d / dtotal, "mem": rss / mem_total, "rss": rss,
                "threads": threads, "state": state, "cmd": cmd[:160],
            })
        prev = cur
        rows.sort(key=lambda r: (r["cpu"], r["rss"]), reverse=True)
        emit({"count": len(rows), "procs": rows[:160]})
        time.sleep(0.6 if first else 2)
        first = False


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "stream"
    try:
        procs() if mode == "procs" else stream()
    except (KeyboardInterrupt, BrokenPipeError):
        pass
