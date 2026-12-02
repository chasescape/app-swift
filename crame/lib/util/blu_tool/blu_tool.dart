import 'package:MMkBaseSDK/MMkBaseSDK.dart';
/// 埋点
class BluTool {
  static track(String eventName, Map<String, dynamic> arguments) {

    print('eventName: $eventName, arguments: $arguments');
    if (eventName.isEmpty || arguments.isEmpty) {
      return;
    }
    CreatureSphinxMedium().obscureInheritSealerChopsteak(
      rideoutForeseeFaithful: eventName,
      getworseSeeLight: arguments,
    );
  }
}
