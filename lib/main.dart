import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/storage/theme_preference_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemePreferenceStorage.load();

  runApp(const ProviderScope(child: TrueLernApp()));
}
