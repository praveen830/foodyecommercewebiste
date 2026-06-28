import 'package:flutter/material.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        // This is a placeholder gradient for the beautiful blue sky
        // as requested, leaving space for future cloud animations.
        gradient: LinearGradient(
          colors: [
            Color(0xFF81D4FA), // Light blue top
            Color(0xFF29B6F6), // Darker blue bottom
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: SafeArea(
        child: child,
      ),
    );
  }
}
