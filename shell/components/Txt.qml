import QtQuick
import qs.config

// Text in the Roamsa voice: Jost, tight, confident.
Text {
    property bool caps: false
    property bool numeric: false
    property int weight: Font.Medium

    color: Theme.ink
    font.family: numeric ? Theme.mono : Theme.font
    font.pixelSize: Theme.size.md
    font.weight: weight
    // Jost and JetBrains Mono are variable fonts; pin the weight axis so huge
    // sizes (which take a different rendering path) stay as heavy as small ones
    font.variableAxes: ({ "wght": weight })
    font.capitalization: caps ? Font.AllUppercase : Font.MixedCase
    font.letterSpacing: caps ? Theme.tracking : 0
    renderType: Text.NativeRendering
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
}
