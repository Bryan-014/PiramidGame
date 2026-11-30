import 'package:flutter_test/flutter_test.dart';
import 'package:pyramidgame/domain/models/profile_photo_choice.dart';

void main() {
  test('uses Google photo when no custom photo exists', () {
    final choice = ProfilePhotoChoice.resolve(google: 'https://example.com/google.jpg');
    expect(choice.origin, ProfilePhotoOrigin.google);
    expect(choice.reference, 'https://example.com/google.jpg');
  });

  test('custom photo takes precedence over Google', () {
    final choice = ProfilePhotoChoice.resolve(
      custom: '/app/profile.jpg',
      google: 'https://example.com/google.jpg',
    );
    expect(choice.origin, ProfilePhotoOrigin.custom);
    expect(choice.reference, '/app/profile.jpg');
  });

  test('uses fallback when neither source has a photo', () {
    expect(ProfilePhotoChoice.resolve().origin, ProfilePhotoOrigin.fallback);
  });
}
