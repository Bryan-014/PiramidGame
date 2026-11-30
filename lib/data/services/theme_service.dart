import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/storage/local_storage.dart';
import '../../core/storage/storage_instance.dart';

class ThemeService {
  static const String _storageKey = 'isDarkMode';
  final LocalStorage? _storage;
  ThemeService([LocalStorage? storage]) : _storage = storage;

  Future<bool> loadTheme() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('usuarios').doc(user.uid).get();
      final remote = doc.data()?[_storageKey];
      if (remote is bool) return remote;
    }
    // Before login, use the device preference as a temporary default.
    final storage = _storage ?? await createAppStorage();
    return await storage.getBool(_storageKey) ?? false;
  }

  Future<bool> saveTheme(bool isDark) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid)
          .set({_storageKey: isDark}, SetOptions(merge: true));
      return true;
    }
    final storage = _storage ?? await createAppStorage();
    return storage.setBool(_storageKey, isDark);
  }

  Future<bool> carregarTema() => loadTheme();
  Future<bool> salvarTema(bool isDark) => saveTheme(isDark);
}
