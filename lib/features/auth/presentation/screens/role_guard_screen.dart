import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class RoleGuardScreen extends ConsumerWidget {
  const RoleGuardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userModelAsync = ref.watch(userModelProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: userModelAsync.when(
          data: (userModel) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (userModel?.role == 'Admin') {
                context.go('/admin');
              } else {
                context.go('/home');
              }
            });
            return const CircularProgressIndicator(color: Colors.deepOrange);
          },
          loading: () => const CircularProgressIndicator(color: Colors.deepOrange),
          error: (error, stack) => Text('Error: $error'),
        ),
      ),
    );
  }
}
