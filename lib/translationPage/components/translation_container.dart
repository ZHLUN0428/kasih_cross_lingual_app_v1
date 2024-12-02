import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kasih_cross_lingual_app/controls/control_audio_transHistory.dart';

class TranslationContainer extends StatefulWidget {
  final double textScale;
  final Map<String, String> languageListMap;
  final String bottomTranslatedText;
  final String upperInputText;
  final String fromLanguage;
  final String toLanguage;
  final void Function(String) onSubmitted;
  final void Function() onClear;
  final void Function(BuildContext) showReportErrorDialog;
  final TranslationRecordControl translationControl;

  const TranslationContainer(
      {super.key,
      required this.textScale,
      required this.languageListMap,
      required this.bottomTranslatedText,
      required this.upperInputText,
      required this.fromLanguage,
      required this.toLanguage,
      required this.onSubmitted,
      required this.onClear,
      required this.translationControl,
      required this.showReportErrorDialog});

  @override
  State<TranslationContainer> createState() => _TranslationContainerState();
}

class _TranslationContainerState extends State<TranslationContainer> {
  late TextEditingController _textTranslateTextController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    _textTranslateTextController = TextEditingController(
      text: widget.translationControl.getCurrentInput(),
    );

    // Listen for text field changes and update TranslationControl
    _textTranslateTextController.addListener(() {
      final newText = _textTranslateTextController.text;
      if (widget.translationControl.getCurrentInput() != newText) {
        widget.translationControl.setCurrentInput(newText);
      }
    });
  }

  @override
  void didUpdateWidget(covariant TranslationContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTextControllerWithTranslationControl();
  }

  void _syncTextControllerWithTranslationControl() {
    final currentInput = widget.translationControl.getCurrentInput();
    if (_textTranslateTextController.text != currentInput) {
      _textTranslateTextController.value = TextEditingValue(
        text: currentInput,
        selection: TextSelection.collapsed(offset: currentInput.length),
      );
    }
  }

  @override
  void dispose() {
    widget.translationControl
        .setCurrentInput(_textTranslateTextController.text);
    _focusNode.dispose(); // Dispose of focus node
    _textTranslateTextController.dispose(); // Clean up resources
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int reverseIndex = widget.translationControl.length() - 1;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double contextHeight = MediaQuery.of(context).size.height;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_focusNode);
      },
      child: Container(
        width: double.infinity,
        height: contextHeight > 780
            ? contextHeight * 0.48
            : contextHeight * contextWidth * 0.00109,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          color: Colors.grey[300],
        ),
        child: Column(
          children: [
            // Input Section
            Flexible(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16.0, 16, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.languageListMap[widget.fromLanguage]!,
                      style: TextStyle(
                        fontSize: 16 / widget.textScale,
                        color: Colors.red,
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: TextField(
                          keyboardType: TextInputType.multiline,
                          minLines: 1,
                          maxLines: null,
                          controller: _textTranslateTextController,
                          decoration: InputDecoration(
                            hintText: 'TRANS_TXTINPUT'.tr(),
                            border: InputBorder.none,
                          ),
                          style: TextStyle(fontSize: 16 / widget.textScale),
                          focusNode: _focusNode,
                          textInputAction: TextInputAction.done,
                          onChanged: (text) {
                            setState(() {
                              widget.translationControl.setCurrentInput(text);
                            });
                          },
                          onSubmitted: widget.onSubmitted,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (_textTranslateTextController.text.isNotEmpty)
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _textTranslateTextController.clear();
                                widget.translationControl.setCurrentInput("");
                                widget.onClear();
                              });
                            },
                            icon: const Icon(Icons.clear, color: Colors.red),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Output Section
            if (widget.bottomTranslatedText.isNotEmpty)
              Flexible(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16.0, 0, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.languageListMap[widget.toLanguage]!,
                        style: TextStyle(
                          fontSize: 16 / widget.textScale,
                          color: Colors.red,
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              widget.bottomTranslatedText,
                              style: TextStyle(fontSize: 16 / widget.textScale),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (reverseIndex >= 0 &&
                              reverseIndex < widget.translationControl.length())
                            IconButton(
                              icon: Icon(
                                widget.translationControl.isRecordStarred(widget
                                        .translationControl
                                        .getItem(reverseIndex))
                                    ? Icons.star
                                    : Icons.star_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                setState(() {
                                  widget.translationControl.togglestarIcon(
                                    reverseIndex,
                                    existInStarred: widget.translationControl
                                        .isRecordStarred(widget
                                            .translationControl
                                            .getItem(reverseIndex)),
                                  );
                                });
                              },
                            ),
                          IconButton(
                            icon: const Icon(Icons.copy, color: Colors.red),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(
                                  text: widget.bottomTranslatedText));
                            },
                          ),
                          if (reverseIndex >= 0 &&
                              reverseIndex < widget.translationControl.length())
                            IconButton(
                              icon: const Icon(Icons.volume_up,
                                  color: Colors.red),
                              onPressed: () {
                                widget.translationControl
                                    .play(reverseIndex, context);
                              },
                            ),
                          IconButton(
                            icon: const Icon(Icons.warning_amber_outlined,
                                color: Colors.red),
                            onPressed: () {
                              widget.showReportErrorDialog(context);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
