import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:al_tayer_customer_app/core/maps/google_maps_config.dart';
import 'package:al_tayer_customer_app/core/services/push_notification_service.dart';
import 'package:al_tayer_customer_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Future<void> bootstrap(Future<void> Function() runApp) async {
  WidgetsFlutterBinding.ensureInitialized();
  configureGoogleMaps();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await PushNotificationService.instance.initialize();
  }

  await setupServiceLocator();
  await runApp();
}
