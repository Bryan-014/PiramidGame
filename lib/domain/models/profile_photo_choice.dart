enum ProfilePhotoOrigin { custom, google, fallback }

class ProfilePhotoChoice {
  const ProfilePhotoChoice(this.reference, this.origin);
  final String? reference;
  final ProfilePhotoOrigin origin;

  factory ProfilePhotoChoice.resolve({String? custom, String? google}) {
    if (custom != null && custom.isNotEmpty) {
      return ProfilePhotoChoice(custom, ProfilePhotoOrigin.custom);
    }
    if (google != null && google.isNotEmpty) {
      return ProfilePhotoChoice(google, ProfilePhotoOrigin.google);
    }
    return const ProfilePhotoChoice(null, ProfilePhotoOrigin.fallback);
  }
}
