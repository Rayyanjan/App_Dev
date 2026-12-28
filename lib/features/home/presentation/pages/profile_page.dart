import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../auth/presentation/bloc/auth_state.dart';


import '../../../../core/theme/theme_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final user = state is Authenticated ? state.user : null;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                CircleAvatar(
                  radius: 40,
                  child: Text(
                    user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                    style: text.headlineMedium,
                  ),
                ),
                const SizedBox(height: 16),
                Text(user.name,
                    textAlign: TextAlign.center, style: text.titleLarge),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.email_rounded),
                        title: Text(user.email),
                        subtitle: const Text('Email'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.badge_rounded),
                        title: Text(user.isOwner ? 'Venue owner' : 'Player'),
                        subtitle: const Text('Account type'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                        value: ThemeMode.system, label: Text('System')),
                    ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                  ],
                  selected: {context.watch<ThemeCubit>().state},
                  onSelectionChanged: (choice) =>
                      context.read<ThemeCubit>().select(choice.first),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => context.read<AuthCubit>().logOut(),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Log out'),
                ),
              ],
            ),
    );
  }
}