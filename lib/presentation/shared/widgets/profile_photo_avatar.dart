import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/services/local_profile_photo_storage.dart';
import 'profile_photo_platform.dart';

class ProfilePhotoAvatar extends StatelessWidget {
  const ProfilePhotoAvatar({super.key, this.radius = 32});
  final double radius;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    if (uid == null) return _fallback();
    return FutureBuilder<String?>(
      key: ValueKey(uid),
      future: LocalProfilePhotoStorage().getReference(uid),
      builder: (context, snapshot) {
        final localPath = snapshot.data;
        if (localPath != null) {
          return CircleAvatar(
            radius: radius,
            backgroundColor: Colors.white24,
            backgroundImage: profilePhotoProvider(localPath),
            onBackgroundImageError: (_, __) {},
          );
        }
        final googlePhoto = user?.photoURL;
        if (googlePhoto != null && googlePhoto.isNotEmpty) {
          return CircleAvatar(
            radius: radius,
            backgroundColor: Colors.white24,
            backgroundImage: NetworkImage(googlePhoto),
            onBackgroundImageError: (_, __) {},
          );
        }
        return _fallback();
      },
    );
  }

  Widget _fallback() => CircleAvatar(
        radius: radius,
        backgroundColor: Colors.white24,
        child: Icon(Icons.person_rounded, color: Colors.white, size: radius),
      );
}
