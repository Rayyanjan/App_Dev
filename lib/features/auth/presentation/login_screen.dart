import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_cubit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final cubit = context.read<AuthCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Campus Lockers Booking')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 16),
          if (state.error != null)
            Text(state.error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (state.loading)
            const Center(child: CircularProgressIndicator())
          else ...[
            FilledButton(
              onPressed: () =>
                  cubit.signIn(_email.text.trim(), _password.text),
              child: const Text('Log in'),
            ),
            TextButton(
              onPressed: () =>
                  cubit.signUp(_email.text.trim(), _password.text),
              child: const Text('Create account'),
            ),
          ],
        ],
      ),
    );
  }
}