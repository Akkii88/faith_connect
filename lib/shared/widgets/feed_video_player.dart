import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'full_screen_video_player.dart';

class FeedVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool isHoverToPlay;

  const FeedVideoPlayer({
    super.key,
    required this.videoUrl,
    this.isHoverToPlay = true,
  });

  @override
  State<FeedVideoPlayer> createState() => _FeedVideoPlayerState();
}

class _FeedVideoPlayerState extends State<FeedVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            _isInitialized = true;
          });
          // Ensure audio is off for feed playback to avoid blasting user
          _controller.setVolume(0.0); 
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openFullScreen() async {
      // CRITICAL: Unmuting here is a direct result of a user click.
      // This is the most reliable way to bypass browser auto-play blocks.
      await _controller.setVolume(1.0);
      
      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FullScreenVideoPlayer(
            videoUrl: widget.videoUrl, 
            controller: _controller,
          ),
        ),
      ).then((_) {
        if (mounted) {
           _controller.setVolume(0.0);
           _controller.pause();
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Container(
        height: 300, // Default height placeholder
        color: Colors.black,
        child: const Center(child: CircularProgressIndicator(color: Colors.white24)),
      );
    }

    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: GestureDetector(
          onTap: _openFullScreen,
          child: Stack(
            fit: StackFit.expand,
            children: [
              VideoPlayer(_controller),
              // Play Icon Overlay - Always visible now since we don't auto-play
              Container(
                color: Colors.black26,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white30, width: 2),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded, 
                      size: 48, 
                      color: Colors.white,
                    ),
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
