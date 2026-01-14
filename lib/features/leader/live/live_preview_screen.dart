import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../shared/widgets/glass_container.dart';
import 'package:faith_connect/features/live/live_repository.dart';
import 'live_stream_screen.dart';

class LivePreviewScreen extends ConsumerStatefulWidget {
  const LivePreviewScreen({super.key});

  @override
  ConsumerState<LivePreviewScreen> createState() => _LivePreviewScreenState();
}

class _LivePreviewScreenState extends ConsumerState<LivePreviewScreen> {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  final _titleController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      _initializeCamera();
    } else {
      if(mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permissions denied')));
      }
    }
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      // Use front camera by default
      final frontCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );
      
      _controller = CameraController(frontCamera, ResolutionPreset.high);
      await _controller!.initialize();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _startLive() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final streamId = await ref.read(liveRepositoryProvider).startStream(_titleController.text);
      if (mounted && _cameras != null && _cameras!.isNotEmpty) {
         final frontCamera = _cameras!.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.front,
            orElse: () => _cameras!.first,
         );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => LiveStreamScreen(
              streamId: streamId,
              camera: frontCamera,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error starting stream: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCameraReady = _controller != null && _controller!.value.isInitialized;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: const Text('Go Live', style: TextStyle(color: Colors.white)),
      ),
      body: Stack(
        children: [
           // Background
           Container(decoration: const BoxDecoration(gradient: AppGradients.leaderBackground)),
           
           if (isCameraReady) 
             Positioned.fill(child: CameraPreview(_controller!))
           else 
             const Center(child: CircularProgressIndicator(color: AppColors.accent)),

           // Overlay UI
           SafeArea(
             child: Padding(
               padding: const EdgeInsets.all(24.0),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.stretch,
                 children: [
                   const Spacer(),
                   
                   // Title Input
                   GlassContainer(
                     child: TextField(
                       controller: _titleController,
                       style: const TextStyle(color: Colors.white),
                       decoration: const InputDecoration(
                         hintText: 'Add a title to your stream...',
                         hintStyle: TextStyle(color: Colors.white60),
                         border: InputBorder.none,
                         prefixIcon: Icon(Icons.edit, color: Colors.white60),
                       ),
                     ),
                   ),
                   const SizedBox(height: 24),
                   
                   // Start Button
                   ElevatedButton(
                     onPressed: _isLoading || !isCameraReady ? null : _startLive,
                     style: ElevatedButton.styleFrom(
                       backgroundColor: Colors.redAccent,
                       padding: const EdgeInsets.symmetric(vertical: 16),
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                     ),
                     child: _isLoading 
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Start Live Video', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                   ),
                 ],
               ),
             ),
           ),
        ],
      ),
    );
  }
}
