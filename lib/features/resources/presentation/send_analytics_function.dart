import 'package:flutter/material.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  Future<void> sendAnalytic(
      String name, String? eventName, String? eventId) async {
    eventName != null
        ? await analytics.logEvent(
            name: name,
            parameters: <String, dynamic>{
              eventName: eventId,
            },
          )
        : await analytics.logEvent(
            name: name,
          );

    debugPrint(name);
    debugPrint('log analytics event succeeded');
  }