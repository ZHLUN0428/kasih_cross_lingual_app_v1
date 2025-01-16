import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
// import 'package:avatar_glow/avatar_glow.dart'; // Remove
import 'package:kasih_cross_lingual_app/controls/control_audio_transHistory.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:showcaseview/showcaseview.dart';

// ignore: must_be_immutable
class ButtonContainer extends StatefulWidget {
  final VoidCallback onLeftButtonPressed;
  final VoidCallback onRightButtonPressed;
  final IconData leftIcon;
  final IconData middleIcon;
  final IconData rightIcon;
  final dynamic audioController;
  final dynamic translationControl;
  final ValueChanged<bool> onLoadingStateChanged;
  int recordNumber;
  final VoidCallback refresh;
  // New GlobalKeys for each button
  final GlobalKey leftButtonKey;
  final GlobalKey middleButtonKey;
  final GlobalKey rightButtonKey;

  ButtonContainer({
    Key? key,
    required this.onLeftButtonPressed,
    required this.onRightButtonPressed,
    required this.leftIcon,
    required this.middleIcon,
    required this.rightIcon,
    required this.audioController,
    required this.translationControl,
    required this.refresh,
    required this.recordNumber,
    required this.leftButtonKey,
    required this.middleButtonKey,
    required this.rightButtonKey,
    required this.onLoadingStateChanged,
  }) : super(key: key);

  @override
  _ButtonContainerState createState() => _ButtonContainerState();
}

class _ButtonContainerState extends State<ButtonContainer>
    with SingleTickerProviderStateMixin {
  bool isRecord = false;
  bool isLongPressed = false;
  final record = Record();

  // Determine the encoder based on platform
  AudioEncoder encoder =
      Platform.isIOS ? AudioEncoder.pcm16bit : AudioEncoder.wav;

  // Animation controller for the custom glow
  late AnimationController _glowController;
  late Animation<double> _glowScale;

  @override
  void initState() {
    super.initState();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1), // length of one pulse
    );

    // Scale from 1.0 to 1.2 (adjust as needed for a bigger or smaller glow)
    _glowScale = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<String> _generateFilePath() async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String filePath = '${appDir.path}/record${widget.recordNumber}.wav';
    widget.recordNumber++;
    print("Generated file path: $filePath");
    return filePath;
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    // Dynamic button size based on both height and width
    final double buttonSize = (screenWidth * screenHeight) * 0.00018;
    final double middleButtonSize = buttonSize * 1.5;
    final double spacing = (screenWidth + screenHeight) * 0.03;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left Button (no change)
        Showcase(
          key: widget.leftButtonKey,
          description: 'TRANS_TUTORIAL_FAVOURITE'.tr(),
          child: GestureDetector(
            onTap: widget.onLeftButtonPressed,
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red[100],
              ),
              child: Icon(widget.leftIcon,
                  size: buttonSize * 0.5, color: Colors.black),
            ),
          ),
        ),
        SizedBox(width: spacing),

        // Middle Button with custom glow
        Showcase(
          key: widget.middleButtonKey,
          description: 'TRANS_TUTORIAL_STT'.tr(),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (isRecord)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _glowScale,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _glowScale.value,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.redAccent.withOpacity(0.6),
                                Colors.redAccent.withOpacity(0.0),
                              ],
                              stops: const [0.6, 1],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              SizedBox(
                height: middleButtonSize,
                width: middleButtonSize,
                child: FloatingActionButton(
                  shape: const CircleBorder(),
                  backgroundColor: isLongPressed ? Colors.white : Colors.red,
                  onPressed: () async {
                    if (!isRecord) {
                      setState(() {
                        isRecord = true;
                        isLongPressed = true;
                      });

                      _glowController.repeat(reverse: true);

                      if (await record.hasPermission()) {
                        final String filePath = await _generateFilePath();
                        widget.audioController.setAudioPath(filePath);

                        await record.start(
                          path: filePath,
                          encoder: encoder,
                          bitRate: 128000,
                          samplingRate: 16000,
                        );
                      }
                    } else {
                      setState(() {
                        isRecord = false;
                        isLongPressed = false;
                      });

                      _glowController.reset();

                      await record.stop();

                      // Handle translation
                      final filePath =
                          widget.audioController.getCurrentAudioPath();
                      final file = File(filePath);
                      if (await file.exists()) {
                        print("Recording saved at: $filePath");
                        var fileBytes = await file.readAsBytes();
                        widget.audioController
                            .setBase64String(base64Encode(fileBytes));
                        setState(() {
                          widget.onLoadingStateChanged(true);
                        });
                        List<String> value = await widget.audioController
                            .recognitionCurrentString(
                          widget.translationControl,
                          context,
                        );
                        if (value[0].isNotEmpty && value[0] != '<{silent}>') {
                          TranslationRecord transLog = TranslationRecord(
                            input: value[0],
                            translatedText: value[1],
                            audioPath: value[2],
                            targetLanguage: value[3],
                          );
                          widget.translationControl.append(transLog);
                          widget.refresh();
                        }
                        setState(() {
                          widget.onLoadingStateChanged(false);
                        });
                      } else {
                        print("Recording file not found at: $filePath");
                      }
                    }
                  },
                  child: Icon(
                    widget.middleIcon,
                    color: isLongPressed ? Colors.red : Colors.white,
                    size: middleButtonSize * 0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: spacing),

        // Right Button (no change)
        Showcase(
          key: widget.rightButtonKey,
          description: 'TRANS_TUTORIAL_HISTORY'.tr(),
          child: GestureDetector(
            onTap: widget.onRightButtonPressed,
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red[100],
              ),
              child: Icon(widget.rightIcon,
                  size: buttonSize * 0.5, color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}
