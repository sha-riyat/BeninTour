import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:benin_tour/core/routing/app_router.dart';
import 'package:benin_tour/features/auth/presentation/controllers/auth_controller.dart';

class ProfilePage extends HookConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final authController = ref.read(authControllerProvider.notifier);
    final user = authState.user;

    Future<void> _handleSignOut() async {
      await authController.signOut();
      if (!context.mounted) return;
      context.go(Routes.welcome);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  radius: 40,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        user?.displayName ?? 'Invité',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(user?.email ?? 'Mode invité'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('À propos de Benin Tour'),
              subtitle: const Text('Crédits et informations sur le projet'),
              onTap: () => context.push(Routes.about),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Politique de confidentialité'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Conditions d’utilisation'),
              onTap: () {},
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: authState.status == AuthStatus.guest
                  ? null
                  : _handleSignOut,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: Colors.black,
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}

// Ancienne section Crédits déplacée vers AboutPage.
