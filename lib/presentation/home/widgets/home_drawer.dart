import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/patterns/result.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/google_auth_service.dart';
import '../../../data/services/firestore_service.dart';
import '../../../data/services/local_storage_service.dart';

import '../../shared/app_design.dart';
import '../../shared/widgets/app_widgets.dart';
import '../../shared/widgets/profile_photo_avatar.dart';
import '../../shared/widgets/profile_photo_editor.dart';
import 'menu_destination.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({
    super.key,
    required this.isDark,
    required this.currentIndex,
    required this.destinations,
    required this.onSelect,
    required this.onThemeToggle,
  });

  final bool isDark;
  final int currentIndex;
  final List<MenuDestination> destinations;
  final ValueChanged<int> onSelect;
  final VoidCallback onThemeToggle;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      child: SafeArea(
        child: Column(
          children: [
          const _DrawerHeader(),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: destinations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (_, index) {
                  final destination = destinations[index];
                  return _DrawerItem(
                    destination: destination,
                    selected: index == currentIndex,
                    onTap: () => onSelect(index),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            const _LogoutButton(),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    AppIconBox(icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, size: 38),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isDark ? 'Modo escuro' : 'Modo claro',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Switch(
                      value: isDark,
                      activeThumbColor: AppColors.primary,
                      onChanged: (_) => onThemeToggle(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => showProfilePhotoEditor(context),
            customBorder: const CircleBorder(),
            child: const ProfilePhotoAvatar(radius: 32),
          ),
          const SizedBox(height: 14),
          Text(
            FirebaseAuth.instance.currentUser?.displayName ?? 'PiramidGame',
            style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
          ),
          TextButton.icon(
            onPressed: () => showProfilePhotoEditor(context),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const Icon(Icons.edit, size: 16),
            label: const Text('Alterar foto'),
          ),
          const SizedBox(height: 5),
          Text(
            'Ranking de Popularidade',
            style: TextStyle(color: Colors.white.withValues(alpha: .86), fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          const AppPill(icon: Icons.school_rounded, label: 'IFPR • Campus Paranaguá', inverted: true),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final MenuDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? AppColors.primary.withValues(alpha: .12) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              AppIconBox(
                icon: selected ? destination.selectedIcon : destination.icon,
                size: 40,
                color: selected ? Colors.white : colorScheme.onSurfaceVariant,
                backgroundColor: selected ? AppColors.primary : colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.title,
                      style: TextStyle(
                        color: selected ? AppColors.primary : colorScheme.onSurface,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destination.subtitle,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatefulWidget {
  const _LogoutButton();

  @override
  State<_LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<_LogoutButton> {
  bool _loading = false;

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text('Deseja encerrar sua sessão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loading = true);
    final repository = AuthRepository(
      AuthService(), GoogleAuthService(),
      FirestoreService(), LocalStorageService(),
    );
    final result = await repository.sair();
    if (!mounted) return;
    setState(() => _loading = false);
    if (result is Success) {
      context.go('/login');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível sair. Tente novamente.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    child: ListTile(
      leading: _loading
          ? const SizedBox(width: 24, height: 24,
              child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.logout_rounded),
      title: const Text('Sair da conta'),
      enabled: !_loading,
      onTap: _loading ? null : _logout,
    ),
  );
}
