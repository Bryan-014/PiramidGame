import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../data/services/local_profile_photo_storage.dart';
import '../../../domain/services/profile_photo_manager.dart';
import 'profile_photo_avatar.dart';
import 'profile_photo_platform.dart';

Future<void> showProfilePhotoEditor(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _ProfilePhotoDialog(),
  );
}

class _ProfilePhotoDialog extends StatefulWidget {
  const _ProfilePhotoDialog();
  @override
  State<_ProfilePhotoDialog> createState() => _ProfilePhotoDialogState();
}

class _ProfilePhotoDialogState extends State<_ProfilePhotoDialog> {
  final _manager = ProfilePhotoManager(LocalProfilePhotoStorage());
  bool _loading = false;

  Future<void> _run(Future<bool> Function(String uid) action, String success) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    setState(() => _loading = true);
    try {
      final changed = await action(uid);
      if (!mounted) return;
      if (!changed) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível atualizar a foto: $error')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Foto de perfil'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const ProfilePhotoAvatar(radius: 48),
          const SizedBox(height: 20),
          if (_loading) const CircularProgressIndicator(),
        ]),
        actions: [
          TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          TextButton.icon(
            onPressed: _loading
                ? null
                : () => _run((uid) async {
                      await _manager.remove(uid);
                      return true;
                    }, 'Foto personalizada removida.'),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Remover'),
          ),
          FilledButton.icon(
            onPressed: _loading
                ? null
                : () => _run((uid) async {
                      final saved = await _manager.pickAndSave(uid);
                      if (saved == null) return false;
                      await evictProfilePhoto(saved);
                      return true;
                    }, 'Foto de perfil atualizada.'),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Escolher foto'),
          ),
        ],
      );
}
