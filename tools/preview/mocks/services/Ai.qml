pragma Singleton
import QtQuick
QtObject {
    property bool enabled: true
    property bool online: true
    property string model: "qwen2.5:3b"
    property var models: ["qwen2.5:3b", "qwen2.5-coder:1.5b"]
    property bool deepOnline: false
    property string deepModel: ""
    property bool deepStarting: false
    property bool useDeep: false
    property int jobs: 0
    property bool busy: false
    property bool thinking: false
    property bool streaming: true
    property string live: "Mostly **firefox** (8.7%) and **code** (12.4%). Nothing is"
    property string liveBrain: "fast"
    property var messages: [
        { role: "user", content: "why does my fan keep spinning up?", brain: "fast" },
        { role: "assistant", brain: "fast", content: "Your CPU sits at 37% with core 15 at 81%, and it's 61°C. That's warm, not hot. The spikes line up with `code` and `firefox` tabs.\n\nIf it bothers you, switch to the balanced profile:\n\n```\npowerprofilesctl set balanced\n```" },
        { role: "user", content: "what's eating cpu right now?", brain: "fast" }
    ]
    property string opsLine: "CPU calm at 37%. code holds 1 GB; GTX 1650 is awake at 41% for no clear reason."
    property string opsLevel: "warn"
    property string opsTime: "10:16"
    property string briefing: "Good morning, Pankaj. Five hours up, 61°C, memory at 56%, all steady. Good moment to commit what you built last night."
    property var craft: ({ request: "free up space from old snaps", command: "sudo snap set system refresh.retain=2", why: "Keeps only two old revisions of each snap.", risk: "careful", pending: false })
    signal answered(string mode, var result)
    function refresh() {}
    function send(t) {}
    function stop() {}
    function clear() {}
    function explain(s) {}
    function summarize(p) {}
    function craftCommand(r) {}
    function approveCraft(c) {}
    function review(c) {}
    function dismissCraft() {}
    function deepStart() {}
    function deepStop() {}
    function ops() {}
    function openConsole() {}
}
