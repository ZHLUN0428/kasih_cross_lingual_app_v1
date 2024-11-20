import 'package:flutter/material.dart';
import 'package:animated_custom_dropdown/custom_dropdown.dart';

class LanguageSelector extends StatelessWidget {
  final Map<String, String> languageListMap;
  final String fromLanguage;
  final String toLanguage;
  final ValueChanged<String> onFromLanguageChanged;
  final ValueChanged<String> onToLanguageChanged;
  final VoidCallback onSwapLanguages;

  const LanguageSelector({
    Key? key,
    required this.languageListMap,
    required this.fromLanguage,
    required this.toLanguage,
    required this.onFromLanguageChanged,
    required this.onToLanguageChanged,
    required this.onSwapLanguages,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // From Language Dropdown
        Expanded(
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.0),
            ),
            color: Colors.transparent,
            elevation: 6,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: CustomDropdown<String>(
                initialItem: languageListMap[fromLanguage]!,
                items: languageListMap.entries
                    .where((entry) => entry.key != toLanguage)
                    .map((entry) => entry.value)
                    .toList(),
                onChanged: (String? value) {
                  if (value != null) {
                    final selectedKey = languageListMap.entries
                        .firstWhere((entry) => entry.value == value)
                        .key;
                    onFromLanguageChanged(selectedKey);
                  }
                },
                decoration: CustomDropdownDecoration(
                  closedFillColor: Colors.white,
                  expandedFillColor: Colors.white,
                  closedBorder: Border.all(color: Colors.red, width: 0.75),
                  expandedBorder: Border.all(color: Colors.red, width: 1),
                  expandedBorderRadius: BorderRadius.circular(10.0),
                  listItemStyle: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                  headerStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Swap Languages Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2.0),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(
                Icons.swap_horiz,
                color: Colors.red,
                size: 28,
              ),
              onPressed: onSwapLanguages,
            ),
          ),
        ),
        // To Language Dropdown
        Expanded(
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18.0),
            ),
            color: Colors.transparent,
            elevation: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: CustomDropdown<String>(
                initialItem: languageListMap[toLanguage]!,
                items: languageListMap.entries
                    .where((entry) => entry.key != fromLanguage)
                    .map((entry) => entry.value)
                    .toList(),
                onChanged: (String? value) {
                  if (value != null) {
                    final selectedKey = languageListMap.entries
                        .firstWhere((entry) => entry.value == value)
                        .key;
                    onToLanguageChanged(selectedKey);
                  }
                },
                decoration: CustomDropdownDecoration(
                  closedFillColor: Colors.white,
                  expandedFillColor: Colors.white,
                  closedBorder: Border.all(color: Colors.red, width: 0.75),
                  expandedBorder: Border.all(color: Colors.red, width: 1),
                  expandedBorderRadius: BorderRadius.circular(10.0),
                  listItemStyle: const TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                  headerStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
