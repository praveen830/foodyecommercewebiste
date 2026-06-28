import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:go_router/go_router.dart';
import 'animation_screen.dart';

class VideoSplashScreen extends StatefulWidget {
  const VideoSplashScreen({super.key});

  @override
  State<VideoSplashScreen> createState() => _VideoSplashScreenState();
}

class _VideoSplashScreenState extends State<VideoSplashScreen> {
  late VideoPlayerController _controller;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      'assets/Foody_Melodies_splash_animation_202606261508.mp4',
    )..initialize().then((_) {
        setState(() {
          _isVideoInitialized = true;
        });
        
        // Mute video so autoplay works on web!
        _controller.setVolume(0.0);
        
        _controller.play();
        _controller.addListener(_checkVideoProgress);
      });
  }

  void _checkVideoProgress() {
    if (_controller.value.isInitialized) {
      if (_controller.value.position >= _controller.value.duration) {
        _controller.removeListener(_checkVideoProgress);
        _navigateToNext();
      }
    }
  }

  void _navigateToNext() {
    if (mounted) {
      context.go('/animation');
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_checkVideoProgress);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: _isVideoInitialized
                ? SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _controller.value.size.width,
                        height: _controller.value.size.height,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  )
                : const CircularProgressIndicator(color: Colors.white),
          ),
          
          if (_isVideoInitialized)
            Positioned(
              top: 50,
              right: 20,
              child: SafeArea(
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.black54,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  onPressed: () {
                    _controller.pause();
                    _navigateToNext();
                  },
                  child: const Text(
                    'Skip Ad',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
