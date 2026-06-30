import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/glassmorphism.dart';
import '../providers/auth_provider.dart';
import 'auth_background.dart';
import 'auth_text_field.dart';
import '../../../../main.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final String? nextRoute;
  const LoginScreen({super.key, this.nextRoute});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        expectedRole: 'User',
      );
      if (widget.nextRoute != null) {
        if (mounted) context.go(widget.nextRoute!);
      }
      // Else GoRouter auth wrapper will automatically redirect if successful
    } catch (e) {
      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleLogin() async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (widget.nextRoute != null) {
        if (mounted) context.go(widget.nextRoute!);
      }
      // Else GoRouter auth wrapper handles redirect
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google Sign-In failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: GlassmorphicContainer(
                width: double.infinity,
                height: 580,
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // User Icon
                        const Icon(
                          Icons.person,
                          size: 64,
                          color: Color(0xFF0C4B82),
                        ),
                        const SizedBox(height: 16),
                        
                        // Title
                        const Text(
                          'User Login',
                          style: TextStyle(
                            fontSize: 32,
                            color: Color(0xFF333333),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Fields
                        AuthTextField(
                          hintText: 'Email', // Used Email instead of Username for Firebase Auth
                          controller: _emailController,
                          validator: (v) => v!.isEmpty ? 'Enter email' : null,
                        ),
                        AuthTextField(
                          hintText: 'Password',
                          controller: _passwordController,
                          obscureText: true,
                          validator: (v) => v!.isEmpty ? 'Enter password' : null,
                        ),
                        const SizedBox(height: 16),
                        
                        // Forgot Password
                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: () => context.push('/forgot-password'),
                            child: const Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: Color(0xFF0C4B82),
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Login Button
                        SizedBox(
                          width: 200,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0C4B82),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            onPressed: _isLoading ? null : _login,
                            child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'Login',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Extra Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: _isLoading ? null : _googleLogin,
                              icon: Image.network(
                                'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/120px-Google_%22G%22_logo.svg.png',
                                height: 24,
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, size: 32),
                              ),
                              tooltip: 'Continue with Google',
                            ),
                            TextButton(
                              onPressed: () {
                                final path = widget.nextRoute != null ? '/register?next=${widget.nextRoute}' : '/register';
                                context.push(path);
                              },
                              child: const Text('Sign Up', style: TextStyle(color: Colors.black54)),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () => context.push('/admin-login'),
                          child: const Text('Admin Login', style: TextStyle(color: Color(0xFF0C4B82), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
