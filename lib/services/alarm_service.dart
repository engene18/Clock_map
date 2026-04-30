import 'package:audioplayers/audioplayers.dart';

class AlarmService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _isRinging = false;

  static Future<void> trigger(String alarmName) async {
    if (_isRinging) return;
    _isRinging = true;

    // Play sound (loop until stopped)
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource('sounds/alarm.mp3'));

    print("ALARM TRIGGERED: $alarmName");
  }

  static Future<void> stop() async {
    if (!_isRinging) return;
    await _player.stop();
    _isRinging = false;
  }
}
