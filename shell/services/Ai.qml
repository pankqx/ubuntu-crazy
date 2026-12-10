pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// The shell's side of SENTINEL (scripts/sentinel.py). Keeps track of the two
// brains, runs the console conversation, the HUD ops feed, the login
// briefing, "explain this", file summaries and the command crafter.
// Commands the crafter writes are only ever run after you press RUN.
Singleton {
    id: root

    readonly property bool enabled: Settings.aiEnabled
    readonly property string script: Quickshell.shellDir + "/scripts/sentinel.py"

    // ── brains ─────────────────────────────────────────────────────────────
    property bool online: false          // fast brain (Ollama) reachable with a model
    property string model: ""
    property var models: []
    property bool deepOnline: false
    property string deepModel: ""
    property bool deepStarting: false
    property bool useDeep: false         // console talks to the deep brain

    // ── state for the UI ───────────────────────────────────────────────────
    property int jobs: 0
    readonly property bool busy: jobs > 0
    property bool thinking: false        // deep brain is reasoning before it answers
    property var messages: []            // console: [{ role, content, brain }]
    property bool streaming: false
    property string opsLine: ""
    property string opsLevel: "ok"
    property string opsTime: ""
    property string briefing: ""
    property var craft: null             // { request, command, why, risk, pending }

    signal answered(string mode, var result)

    // a compact picture of the machine for the model
    function snapshot() {
        const top = Stats.procs.slice().sort((a, b) => b.cpu - a.cpu).slice(0, 5)
            .map(p => ({ name: p.name, pid: p.pid, cpu: +p.cpu.toFixed(3), mem: +p.mem.toFixed(3) }))
        return JSON.stringify({
            cpuModel: Stats.cpuModel, cpu: +Stats.cpu.toFixed(3), freqMHz: Math.round(Stats.freq),
            mem: { pct: +Stats.mem.pct.toFixed(3), usedGB: +(Stats.mem.used / 1e9).toFixed(1), totalGB: +(Stats.mem.total / 1e9).toFixed(1) },
            temps: Stats.temps, load: Stats.load, uptimeMin: Math.round(Stats.uptime / 60),
            gpus: (Stats.gpus || []).map(g => ({ name: g.name, awake: g.awake, util: g.util, temp: g.temp })),
            disks: (Stats.disks || []).map(d => ({ mount: d.mount, pct: +d.pct.toFixed(3) })),
            net: { link: Network.connected ? Network.kind : "none", rxKBs: Math.round(Stats.net.rx / 1024), txKBs: Math.round(Stats.net.tx / 1024) },
            battery: Battery.available ? { pct: Math.round(Battery.percent * 100), charging: Battery.charging } : null,
            top: top,
            log: SysLog.lines.filter(l => l.prio <= 4).slice(-8)
        })
    }

    function base() {
        return ["python3", root.script, "--fast", Settings.aiFastUrl, "--deep", Settings.aiDeepUrl, "--model", Settings.aiFastModel]
    }

    // run sentinel.py; onLine gets every JSON object it prints
    function run(args, onLine, onEnd) {
        const p = job.createObject(root, { command: base().concat(args) })
        p.handler = onLine
        p.finisher = onEnd ?? null
        root.jobs++
        p.running = true
        return p
    }

    Component {
        id: job
        Process {
            id: proc
            property var handler: null
            property var finisher: null
            stdout: SplitParser {
                onRead: line => {
                    let d
                    try { d = JSON.parse(line) } catch (e) { return }
                    if (proc.handler) proc.handler(d)
                }
            }
            onExited: {
                root.jobs = Math.max(0, root.jobs - 1)
                if (proc.finisher) proc.finisher()
                proc.destroy()
            }
        }
    }

    // ── status ─────────────────────────────────────────────────────────────
    function refresh() {
        if (!enabled) return
        run(["status"], d => {
            root.online = d.fast.online && !!d.fast.model
            root.model = d.fast.model || ""
            root.models = d.fast.models || []
            root.deepOnline = d.deep.online
            root.deepModel = d.deep.model || ""
            if (d.deep.online) root.deepStarting = false
        })
    }
    Timer {
        interval: root.deepStarting ? 4000 : 30000
        running: root.enabled
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    onEnabledChanged: if (enabled) refresh()

    // ── the deep brain (bin/roamsa-deep) ────────────────────────────────────
    function deepStart() {
        root.deepStarting = true
        giveUp.restart()
        Quickshell.execDetached(["roamsa-deep", "start"])
    }
    // loading 13 GB can take a while; stop waiting after ~3.5 minutes
    Timer { id: giveUp; interval: 210000; onTriggered: root.deepStarting = false }
    function deepStop() {
        root.deepStarting = false
        root.deepOnline = false
        Quickshell.execDetached(["roamsa-deep", "stop"])
    }

    // ── console ────────────────────────────────────────────────────────────
    // finished messages live in `messages`; the answer being streamed lives
    // in `live` so the transcript isn't rebuilt on every token
    property string live: ""
    property string liveBrain: "fast"
    property var chatJob: null
    function send(text) {
        text = (text || "").trim()
        if (!text || root.streaming) return
        const brain = root.useDeep && root.deepOnline ? "deep" : "fast"
        const history = root.messages.filter(m => m.role !== "error").map(m => ({ role: m.role, content: m.content }))
        begin([{ role: "user", content: text, brain: brain }], brain)
        root.chatJob = run(["ask", "--mode", "chat", "--brain", brain, "--history", JSON.stringify(history),
                            "--snapshot", snapshot(), "--", text], handle, finish)
    }
    function begin(add, brain) {
        root.messages = root.messages.concat(add)
        root.live = ""
        root.liveBrain = brain
        root.streaming = true
        root.thinking = false
    }
    function handle(d) {
        if (d.thinking) root.thinking = true
        if (d.delta !== undefined) { root.thinking = false; root.live += d.delta }
        if (d.error) root.messages = root.messages.concat([{ role: "error", content: d.error, brain: root.liveBrain }])
        if (d.done) root.answered("chat", d)
    }
    function finish() {
        if (root.live.length)
            root.messages = root.messages.concat([{ role: "assistant", content: root.live, brain: root.liveBrain }])
        root.live = ""
        root.streaming = false
        root.thinking = false
        root.chatJob = null
    }
    function stop() { if (root.chatJob) root.chatJob.running = false }
    function clear() { stop(); root.messages = []; root.craft = null }

    // ── explain / summarize: stream into the console ───────────────────────
    function explain(subject) {
        openConsole()
        oneShot("explain", subject, "Explain: " + subject)
    }
    function summarize(path) {
        openConsole()
        oneShot("summarize", path, "Summarise " + path)
    }
    function oneShot(mode, arg, shown) {
        if (!enabled) { root.messages = root.messages.concat([{ role: "error", content: "The AI core is off. Turn it on in Studio > Skin.", brain: "fast" }]); return }
        if (root.streaming) stop()
        begin([{ role: "user", content: shown, brain: "fast" }], "fast")
        root.chatJob = run(["ask", "--mode", mode, "--snapshot", snapshot(), "--", arg], handle, finish)
    }
    function openConsole() { Panels.show("sentinel") }

    // ── command crafter: suggest, show, run only after approval ────────────
    function craftCommand(request) {
        request = (request || "").trim()
        if (!request) return
        openConsole()
        root.craft = { request: request, command: "", why: "", risk: "safe", pending: true }
        run(["ask", "--mode", "command", "--", request], d => {
            if (d.error) root.craft = { request: request, command: "", why: d.error, risk: "safe", pending: false }
            if (d.done) root.craft = { request: request, command: d.command, why: d.why, risk: d.risk, pending: false }
        })
    }
    // a command lifted from an answer: shown as-is, rated by local rules only
    function review(command) {
        command = (command || "").trim()
        if (!command) return
        root.craft = { request: "from Sentinel's answer", command: command, why: "Exactly as written in the answer above.", risk: "careful", pending: true }
        run(["judge", "--", command], d => {
            if (d.done && root.craft && root.craft.command === command)
                root.craft = Object.assign({}, root.craft, { risk: d.risk, pending: false })
        })
    }
    function approveCraft(command) {
        // runs in a terminal you can see; the shell stays open afterwards
        const cmd = String(command ?? (root.craft ? root.craft.command : "")).trim()
        if (!cmd) return
        // the command sits on its own line, so a trailing comment or & can't
        // swallow the "press Enter" footer
        Quickshell.execDetached(["kitty", "--title", "Sentinel // " + cmd.slice(0, 40), "bash", "-c",
                                 cmd + "\ns=$?\necho\necho \"[ exit $s // Enter closes ]\"\nread -r _"])
        root.craft = null
    }
    function dismissCraft() { root.craft = null }

    // ── HUD ops feed ───────────────────────────────────────────────────────
    function ops() {
        if (!enabled) return
        run(["ask", "--mode", "ops", "--snapshot", snapshot()], d => {
            if (d.done) {
                root.opsLine = d.line
                root.opsLevel = d.level
                root.opsTime = Qt.formatTime(new Date(), "hh:mm")
            }
        })
    }
    Timer {
        // only while the HUD is up, and never stacked on a busy brain
        interval: Math.max(1, Settings.aiOpsMinutes) * 60000
        running: root.enabled && Settings.aiOpsFeed && Stats.hudProcs
        repeat: true
        onTriggered: if (!root.streaming) root.ops()
    }
    // first reading shortly after login, once the vitals have warmed up
    Timer {
        interval: 20000
        running: root.enabled && Settings.aiOpsFeed && Stats.hudProcs && root.opsTime === ""
        onTriggered: root.ops()
    }

    // ── login briefing (shown by the lock screen / HUD) ─────────────────────
    function brief() {
        if (!enabled || !online) return
        let text = ""
        run(["ask", "--mode", "brief", "--snapshot", snapshot(), "--time", Qt.formatDateTime(new Date(), "dddd hh:mm")], d => {
            if (d.delta !== undefined) text += d.delta
            if (d.done) root.briefing = d.text || text
        })
    }
    property bool briefed: false
    onOnlineChanged: if (online && !briefed) { briefed = true; brief() }
}
