import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kasih_cross_lingual_app/functions/play_language_voice.dart'; // Ensure correct import

class CardDialog extends StatefulWidget {
  final String text;
  final String language;
  final String? translation;
  final AudioPlayerService audioPlayerService;
  final int index; // Add index for identifying the sentence
  final List<Map<String, String>> cards; // Add cards for passing the data

  const CardDialog({
    super.key,
    required this.text,
    required this.language,
    this.translation,
    required this.audioPlayerService,
    required this.index, // Initialize index
    required this.cards, // Initialize cards
  });

  @override
  // ignore: library_private_types_in_public_api
  _CardDialogState createState() => _CardDialogState();
}

class _CardDialogState extends State<CardDialog> {
  bool _showTranslation = false; // Default to false

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "RES_CARD_DIALOG_TITLE".tr(),
        style: TextStyle(fontSize: 24),
      ),
      contentPadding: EdgeInsets.fromLTRB(25, 10, 25, 16),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.translation != null) ...[
            const Row(
              children: [],
            ),
            const SizedBox(height: 0.0),
          ],
          TextWithSpeakerButton(
            text: widget.text,
            translation: widget.translation,
            showTranslation: _showTranslation,
            language: widget.language,
            onMicPressed: () {
              // Use audioPlayerService to play audio
              widget.audioPlayerService.playLanguageVoice(
                  widget.language, widget.index, widget.cards);
            },
          ),
        ],
      ),
      actions: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('RES_SEARCH_NOT_FOUND_CLOSE'.tr(),
                style: TextStyle(color: Colors.red)),
          ),
        ),
      ],
    );
  }
}

// Inline component for text with translation and mic button
class TextWithSpeakerButton extends StatelessWidget {
  final String text;
  final String? translation;
  final bool showTranslation;
  final VoidCallback onMicPressed; // Callback for mic button press
  final String language;

  const TextWithSpeakerButton(
      {super.key,
      required this.text,
      this.translation,
      required this.showTranslation,
      required this.onMicPressed,
      required this.language});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // First row with text and speaker button
        Row(
          crossAxisAlignment: CrossAxisAlignment
              .center, // Align text and button vertically centered
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 18),
              ),
            ),
            SizedBox(width: 8), // Adjust this value to control the gap
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[350], // Background color of the button
                shape: BoxShape.circle, // Circular shape
              ),
              child: IconButton(
                icon: Icon(Icons.volume_up,
                    size: 30, color: getColor(language)), // Mic icon with size
                onPressed: onMicPressed,
              ),
            ),
          ],
        ),
        // Second row with translation if available
        if (translation != null) ...[
          SizedBox(height: 8.0), // Space between rows
          Text(
            translation!,
            style: TextStyle(fontSize: 13),
          ),
        ],
      ],
    );
  }
}

Color getColor(String language) {
  if (language == 'zh') {
    return Colors.red;
  } else if (language == 'id') {
    return Colors.blue;
  } else if (language == 'en') {
    return Colors.green;
  } else if (language == 'tai') {
    return Colors.orange;
  } else if (language == 'hakka') {
    return Colors.purple;
  }

  return Colors.black;
}
