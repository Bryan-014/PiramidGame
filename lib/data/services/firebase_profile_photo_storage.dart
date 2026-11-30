import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

import '../../domain/services/profile_photo_storage.dart';

/// Optional backend. Instantiate only after Firebase has been configured.
class FirebaseProfilePhotoStorage implements ProfilePhotoStorage {
  FirebaseProfilePhotoStorage({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;
  Reference _photo(String userId) => _storage.ref('profile_photos/$userId');

  @override
  Future<String> save(String userId, List<int> bytes, String fileName) async {
    if (userId.trim().isEmpty) throw ArgumentError('Usuário não autenticado.');
    final extension = fileName.split('.').last.toLowerCase();
    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    await _photo(userId).putData(
      bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
      SettableMetadata(contentType: contentType),
    );
    return _photo(userId).getDownloadURL();
  }

  @override
  Future<String?> getReference(String userId) async {
    try {
      return await _photo(userId).getDownloadURL();
    } on FirebaseException catch (error) {
      if (error.code == 'object-not-found') return null;
      rethrow;
    }
  }

  @override
  Future<void> remove(String userId) async {
    try {
      await _photo(userId).delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') rethrow;
    }
  }
}
