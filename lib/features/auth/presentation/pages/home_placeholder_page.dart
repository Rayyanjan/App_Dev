import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';

// Temporary: replaced by the real home shell in M2.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final user = state is Authenticated ? state.user : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Khelo'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthCubit>().logOut(),
          ),
        ],
      ),
      body: Center(
        child: Text(
          user == null ? '' : 'Hi ${user.name}\nRole: ${user.role.name}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}