pragma Singleton

import Quickshell
import QtQuick

Singleton {
  readonly property string time: Qt.formatDateTime(clock.date, "ddd MMM d hh:mm AP")

  SystemClock {
    id: clock
    precision: SystemClock.Minutes
  }
}
