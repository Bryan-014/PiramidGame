import 'package:image_picker/image_picker.dart';

import 'profile_photo_storage.dart';

class ProfilePhotoManager {
  ProfilePhotoManager(this.storage, {ImagePicker? picker})
      : _picker = picker ?? ImagePicker();

  final ProfilePhotoStorage storage;
  final ImagePicker _picker;
  static const maxBytes = 10 * 1024 * 1024;

  Future<String?> pickAndSave(String userId) async {
    if (userId.trim().isEmpty) throw StateError('Faça login para alterar a foto.');
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 88,
    );
    if (image == null) return null;
    final extension = image.name.split('.').last.toLowerCase();
    if (!const {'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
      throw const FormatException('Use uma imagem JPG, PNG ou WebP.');
    }
    final bytes = await image.readAsBytes();
    if (bytes.isEmpty || bytes.length > maxBytes) {
      throw const FormatException('A imagem deve ter até 10 MB.');
    }
    return storage.save(userId, bytes, image.name);
  }

  Future<String?> current(String userId) => storage.getReference(userId);
  Future<void> remove(String userId) => storage.remove(userId);
}
