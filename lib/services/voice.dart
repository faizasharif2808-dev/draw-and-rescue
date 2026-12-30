import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'progress.dart';

class Voice {
  static final _tts = FlutterTts();

  static Future<void> say(String text) async {
    if (!Progress.voiceOn) return;
    await _tts.stop();
    await _tts.setLanguage('en-US');
    // Speed values mean different things on web and mobile.
    await _tts.setSpeechRate(kIsWeb ? 0.9 : 0.45);
    await _tts.setPitch(1.3);
    await _tts.speak(text);
  }
}
