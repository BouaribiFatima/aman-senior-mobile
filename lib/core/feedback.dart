import 'package:flutter/services.dart';

Future<void> successFeedback() async {
  try {
    await HapticFeedback.mediumImpact();
    await SystemSound.play(SystemSoundType.click);
  } catch (_) {
    // indisponible sur cet appareil : sans importance
  }
}
