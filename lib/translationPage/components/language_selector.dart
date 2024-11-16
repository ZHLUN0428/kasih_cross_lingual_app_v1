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
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 1,
      child: Container(
        alignment: Alignment.center,
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            // From Language Dropdown
            Expanded(
              child: Center(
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
                    closedFillColor: Colors.grey[300],
                    expandedFillColor: Colors.grey[300],
                    closedSuffixIcon:
                        const Icon(Icons.arrow_drop_down, color: Colors.black),
                    expandedSuffixIcon:
                        const Icon(Icons.arrow_drop_up, color: Colors.black),
                    closedBorderRadius: BorderRadius.circular(8.0),
                    expandedBorder:
                        Border.all(color: Colors.blueAccent, width: 1.5),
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
            // Swap Languages Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: IconButton(
                icon: Icon(
                  Icons.compare_arrows_sharp,
                  color: Colors.red[200],
                  size: 28,
                ),
                onPressed: onSwapLanguages,
              ),
            ),
            // To Language Dropdown
            Expanded(
              child: Center(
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
                    closedFillColor: Colors.grey[300],
                    expandedFillColor: Colors.grey[300],
                    closedSuffixIcon:
                        const Icon(Icons.arrow_drop_down, color: Colors.black),
                    expandedSuffixIcon:
                        const Icon(Icons.arrow_drop_up, color: Colors.black),
                    closedBorderRadius: BorderRadius.circular(8.0),
                    expandedBorder:
                        Border.all(color: Colors.blueAccent, width: 1.5),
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
          ],
        ),
      ),
    );
  }
}
