import QtQuick

// 残愠·紫色火焰燃烧
// 鏖战开始动画放完后由残愠规则触发，纯程序化绘制，无需外部图片素材。
Item {
  id: root
  anchors.fill: parent
  z: 100

  property color flameA: "#9D00FF"   // 主紫
  property color flameB: "#5A00A0"   // 深紫
  property color flameC: "#E0B0FF"   // 亮紫

  // 背景压暗，衬出火焰
  Rectangle {
    anchors.fill: parent
    color: "#120018"
    opacity: 0.45
  }

  // 一排上升的紫色火舌
  Repeater {
    model: 16
    Item {
      id: flame
      property real seed: index / 16
      property real startX: root.width * (0.12 + seed * 0.76)
      property int flameW: 34 + (index % 4) * 10
      property int flameH: 120 + (index % 5) * 26
      x: startX - flameW / 2
      y: root.height

      // 用三层椭圆叠出火苗的尖形轮廓
      Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.flameW
        height: parent.flameH
        radius: parent.flameW / 2
        color: root.flameB
        opacity: 0.55
      }
      Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.flameW * 0.66
        height: parent.flameH * 0.72
        radius: parent.flameW * 0.33
        color: root.flameA
        opacity: 0.72
      }
      Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.flameW * 0.34
        height: parent.flameH * 0.44
        radius: parent.flameW * 0.17
        color: root.flameC
        opacity: 0.85
      }

      SequentialAnimation on y {
        id: rise
        running: true
        loops: Animation.Infinite
        PropertyAnimation {
          from: root.height
          to: root.height * (0.34 + (index % 3) * 0.06)
          duration: 1500 + (index % 5) * 170
          easing.type: Easing.OutQuad
        }
        PropertyAnimation { duration: 120 }
      }
      NumberAnimation on opacity {
        from: 0
        to: 0.9
        duration: 320
        easing.type: Easing.InQuad
      }
      // 轻微左右摇曳
      NumberAnimation on x {
        from: startX - flameW / 2 - 8
        to: startX - flameW / 2 + 8
        duration: 900 + (index % 4) * 120
        easing.type: Easing.InOutSine
        loops: Animation.Infinite
      }
    }
  }

  // 居中“残愠”二字，紫色描边，最后随特效淡出
  Text {
    id: label
    anchors.centerIn: parent
    text: "残愠"
    color: root.flameC
    font.pixelSize: 92
    font.bold: true
    style: Text.Outline
    styleColor: root.flameB
    opacity: 0
  }

  ParallelAnimation {
    running: true
    SequentialAnimation {
      PauseAnimation { duration: 260 }
      NumberAnimation { target: label; property: "opacity"; from: 0; to: 1; duration: 420 }
      PauseAnimation { duration: 1500 }
      NumberAnimation { target: label; property: "opacity"; to: 0; duration: 420 }
    }
    SequentialAnimation {
      PauseAnimation { duration: 2400 }
      NumberAnimation { target: root; property: "opacity"; to: 0; duration: 220 }
      ScriptAction { script: roomScene.bigAnim.source = "" }
    }
  }
}
