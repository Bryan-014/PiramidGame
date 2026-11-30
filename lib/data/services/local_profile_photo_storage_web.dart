import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/services/profile_photo_storage.dart';

/// Browser persistence fallback. The picker resizes images before storage.
class LocalProfilePhotoStorage implements ProfilePhotoStorage {
  String _key(String uid) => 'profile_photo_${base64Url.encode(utf8.encode(uid))}';

  @override
  Future<String> save(String userId, List<int> bytes, String fileName) async {
    if (userId.trim().isEmpty) throw ArgumentError('Usuário não autenticado.');
    final extension = fileName.split('.').last.toLowerCase();
    final mime = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'jpg' || 'jpeg' => 'image/jpeg',
      _ => throw const FormatException('Formato de imagem não suportado.'),
    };
    final reference = 'data:$mime;base64,${base64Encode(bytes)}';
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(_key(userId), reference);
    if (!saved) throw StateError('O navegador não conseguiu persistir a imagem.');
    return reference;
  }

  @override
  Future<String?> getReference(String userId) async {
    if (userId.trim().isEmpty) return null;
    return (await SharedPreferences.getInstance()).getString(_key(userId));
  }

  @override
  Future<void> remove(String userId) async {
    await (await SharedPreferences.getInstance()).remove(_key(userId));
  }
}
