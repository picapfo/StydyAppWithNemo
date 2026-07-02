import 'package:audioplayers/audioplayers.dart';

class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _player = AudioPlayer();

  // Путь к твоему файлу, который ты добавила
  static const String click = 'sound/najatie-knopki.mp3';

  Future<void> play(String assetPath) async {
    try {
      await _player.stop();
      // Важно: в AssetSource путь указывается относительно папки assets, 
      // но без самого слова 'assets/'. То есть просто 'sound/ файл.mp3'
      await _player.play(AssetSource(assetPath));
    } catch (e) {
      print('Ошибка воспроизведения звука: $e');
    }
  }

  // Теперь все действия будут использовать твой звук нажатия кнопки
  void playClick() => play(click);
  void playSuccess() => play(click); // Пока используем тот же звук
  void playError() => play(click);
  void playMessage() => play(click);
}
