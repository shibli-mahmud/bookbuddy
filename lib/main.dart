// Default entry point forwards to the dev flavor.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bookbuddy/app/app.dart';
import 'package:bookbuddy/config/app_config.dart';
import 'package:bookbuddy/core/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.init(
    flavorName: 'dev',
    baseUrl: 'https://www.googleapis.com/books/v1',
  );
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.favoritesBox);
  await Hive.openBox(AppConstants.recentViewedBox);
  runApp(const ProviderScope(child: App()));
}
