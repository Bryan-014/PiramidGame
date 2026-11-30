import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pyramidgame/data/services/local_profile_photo_storage.dart';

void main() {
  late Directory root;
  late LocalProfilePhotoStorage storage;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('profile-photo-test-');
    storage = LocalProfilePhotoStorage(directoryProvider: () async => root);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  test('saves and recovers by user id', () async {
    final reference = await storage.save('user-a', [1, 2, 3], 'photo.png');
    expect(await storage.getReference('user-a'), reference);
    expect(await File(reference).readAsBytes(), [1, 2, 3]);
    expect(await storage.getReference('user-b'), isNull);
  });

  test('replaces the prior extension and removes the photo', () async {
    await storage.save('user-a', [1], 'photo.jpg');
    final replacement = await storage.save('user-a', [2, 3], 'photo.png');
    expect(await storage.getReference('user-a'), replacement);
    expect(root.listSync().whereType<File>(), hasLength(1));
    await storage.remove('user-a');
    expect(await storage.getReference('user-a'), isNull);
  });

  test('rejects unsupported formats and unauthenticated users', () async {
    expect(() => storage.save('user-a', [1], 'photo.gif'),
        throwsA(isA<FormatException>()));
    expect(() => storage.save('', [1], 'photo.jpg'),
        throwsA(isA<ArgumentError>()));
  });
}
