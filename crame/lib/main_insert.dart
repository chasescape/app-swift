import 'package:toggle_switch/toggle_switch.dart';

class MainInsert {
  static ToggleSwitch getWithNoamrSwitch() {
    return ToggleSwitch(
      initialLabelIndex: 0,
      totalSwitches: 2,
      labels: ['On', 'Off'],
      onToggle: (index) {
        print('index: $index');
      },
    );
  }

  static ToggleSwitch getWithNormalSwitch() {
    return ToggleSwitch(
      initialLabelIndex: 0,
      totalSwitches: 2,
      labels: ['On', 'Off'],
      onToggle: (index) {
        print('index: $index');
      },
    );
  }
}

// class ToggleSwitch {
//   static bool value = false;
//   static void toggle() {
//     value = !value;
//   }
// }