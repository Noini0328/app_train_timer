// lib/services/sound_service.dart

import 'package:audioplayers/audioplayers.dart';

class SoundService {
  final AudioPlayer _player = AudioPlayer();

  // ピーーー（短め）＋ ピーーー（長め）で表現
  // 実際の音源がない場合はシステムビープを使う
  Future<void> playStart() async {
    // 本番ではasset音源を使う
    // ここではシステムサウンドで代替
    try {
      await _player.play(AssetSource('sounds/beep_start.mp3'));
    } catch (_) {
      // fallback: no-op (実機では音源ファイルを配置してください)
    }
  }

  Future<void> playInterval() async {
    try {
      await _player.play(AssetSource('sounds/beep_short.mp3'));
    } catch (_) {}
  }

  Future<void> playFinish() async {
    try {
      await _player.play(AssetSource('sounds/beep_long.mp3'));
    } catch (_) {}
  }

  void dispose() {
    _player.dispose();
  }
}
