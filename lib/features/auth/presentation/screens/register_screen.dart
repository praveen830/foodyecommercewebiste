import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/glassmorphism.dart';
import '../providers/auth_provider.dart';
import 'auth_background.dart';
import 'auth_text_field.dart';
import '../../../media/presentation/widgets/image_upload_widget.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String? nextRoute;
  const RegisterScreen({super.key, this.nextRoute});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedRole = 'User';
  String? _uploadedPhotoUrl;
  bool _isLoading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordController.text != _confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }
    
    if (_uploadedPhotoUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a profile photo first')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.signUpWithEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
        _selectedRole,
        photoUrl: _uploadedPhotoUrl,
      );
      // Wait a moment for auth state to update, then send verification
      await repo.sendEmailVerification();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful! Verification email sent.')),
        );
        if (widget.nextRoute != null) {
          context.go(widget.nextRoute!);
        } else {
          // If no explicit route, GoRouter redirect will send to role-guard
          context.go('/role-guard');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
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
                height: 850,
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 32,
                            color: Color(0xFF333333),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        const SizedBox(height: 32),
                        AuthTextField(
                          hintText: 'Full Name',
                          controller: _nameController,
                          validator: (v) => v!.isEmpty ? 'Enter name' : null,
                        ),
                        AuthTextField(
                          hintText: 'Email',
                          controller: _emailController,
                          validator: (v) => v!.isEmpty ? 'Enter email' : null,
                        ),
                        AuthTextField(
                          hintText: 'Password',
                          controller: _passwordController,
                          obscureText: true,
                          validator: (v) => v!.length < 6 ? 'Password too short' : null,
                        ),
                        AuthTextField(
                          hintText: 'Confirm Password',
                          controller: _confirmController,
                          obscureText: true,
                          validator: (v) => v!.isEmpty ? 'Confirm password' : null,
                        ),
                        const SizedBox(height: 16),
                        
                        // Profile Image Upload
                        const Text('Profile Photo (Required)', style: TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF333333))),
                        const SizedBox(height: 8),
                        if (_uploadedPhotoUrl == null)
                          ImageUploadWidget(
                            onImageUploaded: (url) {
                              setState(() => _uploadedPhotoUrl = url);
                            },
                          )
                        else
                          Stack(
                            alignment: Alignment.topRight,
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundImage: NetworkImage(_uploadedPhotoUrl!),
                              ),
                              InkWell(
                                onTap: () => setState(() => _uploadedPhotoUrl = null),
                                child: const CircleAvatar(
                                  radius: 12,
                                  backgroundColor: Colors.red,
                                  child: Icon(Icons.close, size: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Role: ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            Radio<String>(
                              value: 'User',
                              groupValue: _selectedRole,
                              onChanged: (val) => setState(() => _selectedRole = val!),
                              activeColor: const Color(0xFF0C4B82),
                            ),
                            const Text('User'),
                            const SizedBox(width: 16),
                            Radio<String>(
                              value: 'Admin',
                              groupValue: _selectedRole,
                              onChanged: (val) => setState(() => _selectedRole = val!),
                              activeColor: const Color(0xFF0C4B82),
                            ),
                            const Text('Admin'),
                          ],
                        ),
                        const SizedBox(height: 16),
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
                            onPressed: _isLoading ? null : _register,
                            child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                                    'Register',
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => context.pop(),
                          child: const Text('Back to Login', style: TextStyle(color: Color(0xFF0C4B82))),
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
