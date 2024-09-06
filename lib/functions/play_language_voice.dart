import 'package:audioplayers/audioplayers.dart';

class AudioPlayerService {
  final AudioPlayer _audioPlayer; // AudioPlayer instance

  // Constructor
  AudioPlayerService() : _audioPlayer = AudioPlayer();

  // Method to play audio for a specific language and index
  Future<void> playLanguageVoice(String language, int index, List<Map<String, String>> cards) async {
    // Stop any currently playing audio
    await _audioPlayer.stop();

    // Extract the path and play the audio
    String path = cards[index]["${language}_voice"]?.replaceAll("assets/", "") ?? "";
    if (path.isNotEmpty) {
      await _audioPlayer.play(AssetSource(path));
    }
  }

  // Method to stop audio
  Future<void> stop() async {
    await _audioPlayer.stop();
  }
}
