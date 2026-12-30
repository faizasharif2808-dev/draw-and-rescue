import 'package:flame_audio/flame_audio.dart';

import 'progress.dart';

class Audio {
  static bool _playing = false;

  static void play(String file) {
    if (Progress.soundOn) FlameAudio.play(file);
  }

  // Call from a tap: browsers block sound before the first one.
  static void startMusic() {
    if (_playing || !Progress.musicOn) return;
    _playing = true;
    FlameAudio.bgm.play('music.wav', volume: Progress.volume);
  }

  static void stopMusic() {
    _playing = false;
    FlameAudio.bgm.stop();
  }
}
