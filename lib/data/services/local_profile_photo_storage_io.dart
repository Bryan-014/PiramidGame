import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../domain/services/profile_photo_storage.dart';

class LocalProfilePhotoStorage implements ProfilePhotoStorage {
  LocalProfilePhotoStorage({Future<Directory> Function()? directoryProvider})
      : _directoryProvider = directoryProvider;

  final Future<Directory> Function()? _directoryProvider;

  Future<Directory> _directory() async {
    final provider = _directoryProvider;
    if (provider != null) return provider();
    final support = await getApplicationSupportDirectory();
    final directory = Directory(path.join(support.path, 'profile_photos'));
    await directory.create(recursive: true);
    return directory;
  }

  @override
  Future<String> save(String userId, List<int> bytes, String fileName) async {
    if (userId.trim().isEmpty) throw ArgumentError('Usuário não autenticado.');
    final extension = path.extension(fileName).toLowerCase();
    if (!const ['.jpg', '.jpeg', '.png', '.webp'].contains(extension)) {
      throw const FormatException('Formato de imagem não suportado.');
    }
    final directory = await _directory();
    final safeId = _safeId(userId);
    final target = File(path.join(directory.path, '$safeId$extension'));
    // Write atomically so a failed replacement does not leave a partial image.
    final temporary = File('${target.path}.tmp');
    await temporary.writeAsBytes(bytes, flush: true);
    if (await target.exists()) await target.delete();
    final saved = await temporary.rename(target.path);
    // Remove an older extension after a successful replacement.
    for (final file in directory.listSync().whereType<File>()) {
      if (path.basename(file.path).startsWith('$safeId.') &&
          file.path != saved.path) {
        await file.delete();
      }
    }
    return saved.path;
  }

  @override
  Future<String?> getReference(String userId) async {
    if (userId.trim().isEmpty) return null;
    final directory = await _directory();
    for (final extension in ['.jpg', '.jpeg', '.png', '.webp']) {
      final file = File(path.join(directory.path, '${_safeId(userId)}$extension'));
      if (await file.exists()) return file.path;
    }
    return null;
  }

  @override
  Future<void> remove(String userId) async {
    final reference = await getReference(userId);
    if (reference != null) await File(reference).delete();
  }

  String _safeId(String userId) => userId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
}
export 'local_profile_photo_storage_io.dart'
    if (dart.library.html) 'local_profile_photo_storage_web.dart';
