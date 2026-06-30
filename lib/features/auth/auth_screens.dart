import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'user@skytravel.test');
  final _password = TextEditingController(text: 'password');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);

    return AppScaffold(
      title: 'Masuk',
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            padding: const EdgeInsets.all(20),
            shrinkWrap: true,
            children: [
              Icon(Icons.flight_takeoff,
                  size: 72, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 20),
              SectionCard(
                child: isRemoteBackend
                    ? Column(
                        children: [
                          if (state.remoteError != null) ...[
                            Text(
                              state.remoteError!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error),
                            ),
                            const SizedBox(height: 12),
                          ],
                          FilledButton.icon(
                            onPressed: state.isInitializing
                                ? null
                                : () async {
                                    await ref
                                        .read(appStateProvider.notifier)
                                        .loginWithGoogle();
                                    if (!context.mounted) return;
                                    final from = _safeRedirectPath(
                                        GoRouterState.of(context)
                                            .uri
                                            .queryParameters['from']);
                                    if (ref.read(appStateProvider).isLoggedIn) {
                                      context.go(from ?? '/');
                                    }
                                  },
                            icon: state.isInitializing
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.login),
                            label: const Text('Masuk dengan Google'),
                          ),
                        ],
                      )
                    : Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _email,
                              decoration:
                                  const InputDecoration(labelText: 'Email'),
                              validator: AppValidators.email,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _password,
                              obscureText: true,
                              decoration:
                                  const InputDecoration(labelText: 'Password'),
                              validator: (value) =>
                                  AppValidators.requiredText(value, 'Password'),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () {
                                if (!_formKey.currentState!.validate()) return;
                                ref
                                    .read(appStateProvider.notifier)
                                    .loginUser(email: _email.text.trim());
                                final from = _safeRedirectPath(
                                    GoRouterState.of(context)
                                        .uri
                                        .queryParameters['from']);
                                context.go(from ?? '/');
                              },
                              child: const Text('Masuk'),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _safeRedirectPath(String? value) {
  if (value == null || value.isEmpty) return null;
  if (!value.startsWith('/') || value.startsWith('//')) return null;
  if (value.startsWith('/login')) return null;
  return value;
}
