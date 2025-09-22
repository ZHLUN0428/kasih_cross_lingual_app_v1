import 'package:audioplayers/audioplayers.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path; // For safer path handling

class AudioPlayerService {
  final AudioPlayer _audioPlayer; // AudioPlayer instance

  // Constructor
  AudioPlayerService() : _audioPlayer = AudioPlayer();

  // Method to play audio for a specific language and index
  Future<void> playLanguageVoice(
      String language, int index, List<Map<String, String>> cards) async {
    // Stop any currently playing audio
    await _audioPlayer.stop();

    // Extract the relative path from the card
    String relativePath = cards[index]["${language}_voice"] ?? "";

    if (relativePath.isEmpty) {
      print('No audio path provided for language: $language');
      return;
    }

    // Construct the full path safely using the 'path' package
    String fullPath = await getFullPath(relativePath);

    // Debug: Print the full path to verify correctness
    print('Attempting to play audio at path: $fullPath');

    // Check if the file exists
    File audioFile = File(fullPath);
    if (await audioFile.exists()) {
      await _audioPlayer.play(DeviceFileSource(fullPath));
      print('Playing audio from: $fullPath');
    } else {
      print('Audio file does not exist at path: $fullPath');
      // Optionally, show a message to the user
      // Example:
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Audio file not found')),
      // );
    }
  }

  // Method to stop audio
  Future<void> stop() async {
    await _audioPlayer.stop();
  }

  // Helper function to get the full path from a relative path
  Future<String> getFullPath(String relativePath) async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    return path.join(appDocDir.path, relativePath);
  }
}
