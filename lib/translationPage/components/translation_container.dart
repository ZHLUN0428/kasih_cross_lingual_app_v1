import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class TranslationContainer extends StatelessWidget {
  final double contextHeight;
  final double textScale;
  final Map<String, String> languageListMap;
  final TextEditingController textTranslateTextController;
  final FocusNode focusNode;
  final String bottomTranslatedText;
  final String fromLanguage;
  final String toLanguage;
  final void Function(String) onSubmitted;

  const TranslationContainer({
    Key? key,
    required this.contextHeight,
    required this.textScale,
    required this.languageListMap,
    required this.textTranslateTextController,
    required this.focusNode,
    required this.bottomTranslatedText,
    required this.fromLanguage,
    required this.toLanguage,
    required this.onSubmitted,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(focusNode);
      },
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        width: double.infinity,
        height: contextHeight * 0.49,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          color: Colors.grey[300],
        ),
        child: Column(
          children: [
            Flexible(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      languageListMap[fromLanguage]!,
                      style: TextStyle(
                        fontSize: 16 / textScale,
                        color: Colors.red,
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: TextField(
                          keyboardType: TextInputType.multiline,
                          minLines: 1,
                          maxLines: null,
                          controller: textTranslateTextController,
                          decoration: InputDecoration(
                            hintText: 'TRANS_TXTINPUT'.tr(),
                            border: InputBorder.none,
                          ),
                          style: TextStyle(fontSize: 16 / textScale),
                          focusNode: focusNode,
                          textInputAction: TextInputAction.done,
                          onSubmitted: onSubmitted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (bottomTranslatedText.isNotEmpty)
              Flexible(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        languageListMap[toLanguage]!,
                        style: TextStyle(
                          fontSize: 16 / textScale,
                          color: Colors.red,
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: Text(
                              bottomTranslatedText,
                              style: TextStyle(fontSize: 16 / textScale),
                            ),
                          ),
                        ),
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
