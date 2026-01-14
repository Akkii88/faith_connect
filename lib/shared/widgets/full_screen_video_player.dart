import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../core/theme/app_colors.dart';

class FullScreenVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final VideoPlayerController? controller; // Accept existing controller

  const FullScreenVideoPlayer({super.key, required this.videoUrl, this.controller});

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isError = false;
  bool _showControls = true;
  bool _isUsingExternalController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _isUsingExternalController = true;
      _controller = widget.controller!;
      _initializeExistingController();
    } else {
      _initializeVideo();
    }
  }

  void _initializeExistingController() {
    // Controller is already initialized
    // Just ensure volume is UP and it is Playing
    _controller.setVolume(1.0);
    if (!_controller.value.isPlaying) {
      _controller.play();
    }
    setState(() {});
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller.initialize();
      // Ensure volume is ON before playing
      await _controller.setVolume(1.0); 
      await _controller.play();
      setState(() {});
    } catch (error) {
       debugPrint('Video initialization error: $error');
       setState(() => _isError = true);
    }
  }

  @override
  void dispose() {
    // Only dispose if we created it
    if (!_isUsingExternalController) {
      _controller.dispose();
    } else {
      // If external, we ideally want to pause it or reset volume when leaving?
      // Let's just MUTE it so it doesn't blast on the feed
       _controller.setVolume(0.0);
    }
    super.dispose();
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        alignment: Alignment.center, // Center the content
        children: [
          // 1. Video Layer
          Center(
            child: _isError
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, color: AppColors.error, size: 48),
                      SizedBox(height: 16),
                      Text("Failed to load video", style: TextStyle(color: Colors.white)),
                    ],
                  )
                : _controller.value.isInitialized
                    ? AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      )
                    : const CircularProgressIndicator(color: AppColors.accent),
          ),

          // 2. Interaction Layer (Tap to toggle controls/play)
          GestureDetector(
            onTap: () {
              // Single tap to toggle controls visibility
              // OR double tap to play/pause? 
              // For simplicity: Tap toggles overlay. 
              // Center Play button handles playback.
               _toggleControls();
            },
            behavior: HitTestBehavior.translucent,
            child: Container(color: Colors.transparent),
          ),

          // 3. UI Overlays (Controls)
          if (_isError == false && _controller.value.isInitialized) ...[
            
            // Top Gradient Shadow
            if (_showControls)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 100,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black54, Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // Back Button (Top Left)
            if (_showControls)
            Positioned(
              top: 50,
              left: 20,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black26, 
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                ),
              ),
            ),

            // Sound Toggle (Top Right)
            if (_showControls)
            Positioned(
              top: 50,
              right: 20,
              child: GestureDetector(
                onTap: () {
                   setState(() {
                      if (_controller.value.volume > 0) {
                        _controller.setVolume(0.0);
                      } else {
                        _controller.setVolume(1.0);
                      }
                   });
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _controller.value.volume == 0 ? AppColors.accent.withOpacity(0.8) : Colors.black26, 
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                    boxShadow: _controller.value.volume == 0 ? [
                       BoxShadow(color: AppColors.accent.withOpacity(0.4), blurRadius: 10, spreadRadius: 2)
                    ] : [],
                  ),
                  child: Icon(
                    _controller.value.volume > 0 ? Icons.volume_up : Icons.volume_off,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),

            // Large Central "TAP TO UNMUTE" if muted (even if controls hidden)
            if (_controller.value.volume == 0 && _controller.value.isInitialized)
            Center(
               child: IgnorePointer(
                 ignoring: false,
                 child: GestureDetector(
                   onTap: () {
                     setState(() {
                        _controller.setVolume(1.0);
                     });
                   },
                   child: Container(
                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                     decoration: BoxDecoration(
                       color: Colors.black54,
                       borderRadius: BorderRadius.circular(30),
                       border: Border.all(color: AppColors.accent.withOpacity(0.5)),
                     ),
                     child: Row(
                       mainAxisSize: MainAxisSize.min,
                       children: [
                         const Icon(Icons.volume_off, color: Colors.white, size: 24),
                         const SizedBox(width: 12),
                         const Text(
                           "TAP TO UNMUTE",
                           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                         ),
                       ],
                     ),
                   ),
                 ),
               ),
            ),

            // Center Play/Pause Button
            if (_showControls || !_controller.value.isPlaying)
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.value.isPlaying ? _controller.pause() : _controller.play();
                  });
                },
                child: AnimatedOpacity(
                  opacity: _showControls || !_controller.value.isPlaying ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white24, width: 2),
                    ),
                    child: Icon(
                      _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Gradient Shadow & Progress
            if (_showControls)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 80,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Colors.black87],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Progress Bar (Pinned to very bottom)
             if (_showControls)
             Positioned(
                bottom: 30,
                left: 20,
                right: 20,
                child: VideoProgressIndicator(
                  _controller,
                  allowScrubbing: true,
                  colors: const VideoProgressColors(
                    playedColor: AppColors.accent,
                    bufferedColor: Colors.white24,
                    backgroundColor: Colors.white12,
                  ),
                ),
             )
          ],
        ],
      ),
    );
  }
}
