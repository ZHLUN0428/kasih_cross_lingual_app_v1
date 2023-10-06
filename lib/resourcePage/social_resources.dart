import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'resource_main_page.dart';
import '../control_page_and_auth.dart';

class SocialResources extends StatefulWidget {
  const SocialResources({Key? key, required this.currentPage})
      : super(key: key);
  final IndexControl currentPage;
  @override
  State<SocialResources> createState() => _SocialResourcesState();
}

class _SocialResourcesState extends State<SocialResources> {
  final double listMargin = 20.0.w;

  // Sample phonebook data

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> cardData = [
      {
        'name': 'RES_PH_HOME_APPBAR_TXT'.tr(),
        'phone': '123-456-7890',
      },
      {
        'name': 'Caring for Dementia Patients',
        'phone': '987-654-3210',
      },
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
      ),
      body: Container(
        margin: EdgeInsets.only(left: listMargin, right: listMargin),
        child: ListView.separated(
          itemCount: cardData.length,
          separatorBuilder: (context, index) {
            return const SizedBox(height: 2.0); // Card spacing
          },
          // Create cards (name, color)
          itemBuilder: (context, index) {
            final cardInfo = cardData[index];
            return Padding(
              padding: const EdgeInsets.only(top: 16.0),
              // Spacing between the first card and app bar
              child: buildListItem(
                cardInfo['name'] ?? '', // Get name
                Colors.white,
                Icons.phone, // Red phone icon
                cardInfo['phone'] ?? '', // Get phone number
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildListItem(
      String title, Color color, IconData icon, String phoneNumber) {
    return InkWell(
      onTap: () {
        print("$title tapped!");
      },
      child: Card(
        elevation: 4, // Adds elevation (shadow) to the card
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Container(
          color: color,
          height: 80, // Card height
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2, // Show at most 1 line of text
                      overflow: TextOverflow
                          .ellipsis, // Show ellipsis (...) if text overflows
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8.0), // Vertical spacing
                    Text(
                      phoneNumber,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black, // or any other color
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(), // Use Spacer to align elements to the right
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Icon(
                  icon,
                  color: Colors.red, // Red color
                  size: 32.0, // Icon size
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
