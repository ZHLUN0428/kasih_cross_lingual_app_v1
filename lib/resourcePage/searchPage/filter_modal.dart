import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class FilterModal extends StatefulWidget {
  final Set<String>
      currentFilters; // Set of selected filters' titles from parent
  final ValueChanged<Set<String>> onFiltersChanged;

  const FilterModal({
    Key? key,
    required this.currentFilters,
    required this.onFiltersChanged,
  }) : super(key: key);

  @override
  _FilterModalState createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  late Set<String> selectedFilters; // Local copy of selected filters
  late Set<String>
      previousFilters; // Copy of filters when the modal was first opened

  final List<Map<String, String>> filterOptions = [
    {
      'imagePath': 'assets/backgrounds/general_caring.png',
      'title': 'HOME_DAILY_CARE_TXT'.tr(),
      'key': 'Daily'
    },
    {
      'imagePath': 'assets/backgrounds/taking_care.png',
      'title': 'HOME_DEMENTIA_CARE_TXT'.tr(),
      'key': 'Dementia'
    },
    {
      'imagePath': 'assets/backgrounds/wound_care.jpg',
      'title': 'HOME_WOUND_CARE_TXT'.tr(),
      'key': 'Wound'
    },
    {
      'imagePath': 'assets/backgrounds/phrases.png',
      'title': 'RES_MAIN_PHRASES'.tr(),
      'key': 'Phrases'
    },
    {
      'imagePath': 'assets/backgrounds/sentences.png',
      'title': 'RES_SENTENCE_TXT'.tr(),
      'key': 'Sentences'
    },
  ];

  @override
  void initState() {
    super.initState();
    selectedFilters = Set.from(
        widget.currentFilters); // Initialize with current filters' titles
    previousFilters = Set.from(widget
        .currentFilters); // Initialize previousFilters with the same filters
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height:
          MediaQuery.of(context).size.height * 0.8, // 80% of the screen height
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RES_SEARCH_FILTER_TITLE'.tr(),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          // Generate filter options dynamically from the list
          Expanded(
            child: ListView.builder(
              itemCount: filterOptions.length + 1, // Adding 1 for the buttons
              itemBuilder: (context, index) {
                if (index < filterOptions.length) {
                  // Display filter options
                  final option = filterOptions[index];
                  return Column(
                    children: [
                      _buildFilterOptionTile(
                        option['imagePath']!,
                        option['title']!,
                        option['key']!,
                      ),
                      if (index < filterOptions.length - 1)
                        const SizedBox(height: 10), // Gap between options
                    ],
                  );
                } else {
                  // Display buttons after the last tile
                  return _buildButtons(); // Separate method for buttons
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // Method to build the buttons directly below the tiles
  Widget _buildButtons() {
    return Padding(
      padding:
          const EdgeInsets.only(top: 10.0), // Optional padding for aesthetics
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(
                  context); // Close the modal without applying filters
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey, // Grey color for Cancel button
            ),
            child: Text(
              'HOME_RATE_CANCEL_TXT'.tr(),
              style: TextStyle(color: Colors.white),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (!setEquals(previousFilters, selectedFilters)) {
                // Correct set comparison
                Navigator.pop(context);
                widget.onFiltersChanged(selectedFilters);
                // Apply selected filters only if changed
              } else {
                Navigator.pop(context); // Close the modal
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, // Red color for Search button
            ),
            child: Text(
              'RES_SEARCH_SEARCH'.tr(),
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Method to build each filter option tile with a blue border if selected
  Widget _buildFilterOptionTile(String imagePath, String title, String key) {
    bool isSelected =
        selectedFilters.contains(key); // Check if this filter is selected
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedFilters.remove(key); // Deselect if already selected
          } else {
            selectedFilters.add(key); // Select if not already selected
          }
        });
      },
      child: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
              border: Border.all(
                color: isSelected
                    ? Colors.blue
                    : Colors.transparent, // Blue border if selected
                width: isSelected ? 1.0 : 0, // Thicker border if selected
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.0),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  isSelected
                      ? const Color.fromRGBO(0, 0, 255,
                          0.3) // More prominent blue overlay if selected
                      : Colors.transparent,
                  BlendMode.srcOver,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                  height: MediaQuery.of(context).size.height * 0.15,
                ),
              ),
            ),
          ),
          if (isSelected) // Checkmark icon only if selected
            const Positioned(
              top: 8.0,
              right: 8.0,
              child: Icon(
                Icons.check_circle,
                color: Colors.blueAccent,
                size: 30.0,
              ),
            ),
          Positioned.fill(
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 24 / MediaQuery.of(context).textScaleFactor,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
