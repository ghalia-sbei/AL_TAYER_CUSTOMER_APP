import 'package:al_tayer_customer_app/app/app.dart';
import 'package:al_tayer_customer_app/app/bootstrap.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  await bootstrap(() async {
    runApp(const App());
  });
}
