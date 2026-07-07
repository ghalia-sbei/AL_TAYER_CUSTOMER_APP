import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:flutter/material.dart';

Future<void> bootstrap(Future<void> Function() runApp) async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  await runApp();
}
