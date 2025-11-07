// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
//import 'package:kasih_cross_lingual_app/main.dart';

//import '../../controls/control_page_and_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kasih_cross_lingual_app/features/resources/presentation/send_analytics_function.dart';
import 'package:kasih_cross_lingual_app/app/appBar.dart';  // For Kasih App Bar

class SocialResources extends StatefulWidget {
  const SocialResources({Key? key})
      : super(key: key);
  // final IndexControl currentPage;
  @override
  State<SocialResources> createState() => _SocialResourcesState();
}

class _SocialResourcesState extends State<SocialResources> {
  // Sample phonebook data
  @override
  void initState() {
    super.initState();
    sendAnalytic('緊急電話號碼', '', '');
  }

  // FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  // Future<void> sendAnalytic(
  //     String name, String? eventName, String? eventId) async {
  //   eventName != null
  //       ? await analytics.logEvent(
  //           name: name,
  //           parameters: <String, dynamic>{
  //             eventName: eventId,
  //           },
  //         )
  //       : await analytics.logEvent(
  //           name: name,
  //         );

  //   debugPrint(name);
  //   debugPrint('log analytics event succeeded');
  // }

  @override
  Widget build(BuildContext context) {
    final double contextHeight = MediaQuery.of(context).size.height;
    final double contextWidth = MediaQuery.of(context).size.width;
    final double listMargin = contextWidth * 0.05;

    //list
    List<Map<String, String>> cardData = [
      {
        'name': 'PHONE_POLICE'.tr(),
        'phone': '110',
      },
      {
        'name': 'PHONE_EMERGENCY'.tr(),
        'phone': '119',
      },
      {
        'name': 'PHONE_113'.tr(),
        'phone': '113',
      },
      {
        'name': 'PHONE_1955LABOR'.tr(),
        'phone': '1955',
      },
      {
        'name': 'PHONE_IDINTP'.tr(),
        'phone': '02-8752-6170',
      },
      {
        'name': 'PHONE_KDIE_SMS'.tr(),
        'phone': '0911-510-420',
      },
      {
        'name': 'PHONE_ACCIDENT'.tr(),
        'phone': '02-2571-5591',
      },
      {
        'name': 'PHONE_HELPLINE'.tr(),
        'phone': '1999',
      },
    ];

    return Scaffold(
      appBar: buildAppBar(context, subtitle: "RES_MAIN_SOCIAL".tr()),
      resizeToAvoidBottomInset: false,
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
                  context),
            );
          },
        ),
      )
    );
  }

  Widget buildListItem(String title, Color color, IconData icon,
      String phoneNumber, BuildContext context) {
    final double contextWidth = MediaQuery.of(context).size.width;
    final double contextHeight = MediaQuery.of(context).size.height;
    final double textScale = MediaQuery.of(context).textScaler.scale(1);
    final double containerMargin = contextWidth * 0.01;
    return Material(
      color: Colors.transparent, 
      child: InkWell(
        onTap: () {
          _makePhoneCall(phoneNumber);
        },
        child: Container(
          margin: EdgeInsets.only(left: containerMargin, right: containerMargin),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0),
            color: color,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.5),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          height: contextHeight * 0.11, // Container height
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
                      style: TextStyle(
                        fontSize: 15 / textScale,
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
      )
    );
  }
}

// Helper function to launch the phone dialer
Future<void> _makePhoneCall(String phoneNumber) async {
  final Uri launchUri = Uri(
    scheme: 'tel',
    path: phoneNumber,
  );
  await launchUrl(launchUri);
}
