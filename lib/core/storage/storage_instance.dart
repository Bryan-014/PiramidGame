import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_storage.dart';
import 'shared_preferences_storage.dart';
import 'sqlite_storage.dart';

Future<LocalStorage> createAppStorage() async {
  if (kIsWeb) {
    return SharedPreferencesStorage(await SharedPreferences.getInstance());
  }
  return SqliteStorage();
}
