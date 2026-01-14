import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart'; // Import Dio
import 'package:flutter/foundation.dart'; // Import kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';


import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_gradients.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../../../../shared/widgets/glass_text_field.dart';
import '../../shared/data/chat_repository.dart';
import '../../../../core/models/message_model.dart'; // Import MessageModel

class ChatScreen extends ConsumerStatefulWidget {
  final String otherUserId;
  final String otherUserName;
  final String otherUserAvatar;

  const ChatScreen({
    super.key,
    required this.otherUserId,
    required this.otherUserName,
    required this.otherUserAvatar,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _chatId;

  // Audio Recording
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _messageController.addListener(() {
      setState(() {});
    });
    _initializeChat();
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    try {
      setState(() => _errorMessage = null);
      if (widget.otherUserId.isEmpty) throw Exception("Invalid user ID");
      
      final chatId = await ref.read(chatRepositoryProvider).getChatId(widget.otherUserId);
      if (mounted) {
        setState(() {
          _chatId = chatId;
        });
      }
    } catch (e) {
      debugPrint('Error initializing chat: $e');
      if (mounted) {
        setState(() {
          // Check for common Supabase errors
          if (e.toString().contains('401')) {
            _errorMessage = "Unauthorized access. Please login again.";
          } else if (e.toString().contains('403')) {
            _errorMessage = "Policy violation (RLS). Unable to start chat.";
          } else {
             _errorMessage = "Connection error: $e";
          }
        });
      }
    }
  }

  Future<void> _sendMessage({
    String? text, 
    File? file, 
    List<int>? fileBytes, 
    String? fileName, 
    String? mimeType,
    MessageType type = MessageType.text
  }) async {
    if (_chatId == null) return;
    if (text == null && file == null && fileBytes == null) return; // Nothing to send

    try {
      await ref.read(chatRepositoryProvider).sendMessage(
        _chatId!,
        text ?? '', 
        type,
        file: file,
        fileBytes: fileBytes,
        fileName: fileName,
        mimeType: mimeType,
      );
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to send: $e')));
      }
    }
  }

  void _onSendText() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    _sendMessage(text: text, type: MessageType.text);
  }

  // --- Audio Logic ---
  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.hasPermission()) {
        String path = '';
        if (!kIsWeb) {
           final directory = await getApplicationDocumentsDirectory();
           path = '${directory.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a';
        }
        
        await _audioRecorder.start(const RecordConfig(), path: path);
        setState(() => _isRecording = true);

        if (mounted) {
          _showRecordingDialog(path);
        }
      }
    } catch (e) {
      debugPrint('Recording error: $e');
    }
  }

  Future<void> _stopRecording() async {
      // Logic handled in dialog for now, or if we need external stop
      // This method might not be needed if dialog handles it fully, 
      // providing it for completeness if reused.
    try {
      final path = await _audioRecorder.stop();
      setState(() => _isRecording = false);
    } catch (e) {
      debugPrint('Stop recording error: $e');
    }
  }

  void _showRecordingDialog(String filePath) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            String? recordedPath; 
            return AlertDialog(
              backgroundColor: Colors.black87,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                   if (_isRecording) ...[
                      const Icon(Icons.mic, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      const Text("Recording...", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text("Kindly speak now", style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 24),
                      FloatingActionButton(
                        backgroundColor: Colors.red,
                        onPressed: () async {
                           final path = await _audioRecorder.stop();
                           setState(() => _isRecording = false);
                           recordedPath = path; // Save the path/url returned by stop()
                           setDialogState(() {}); // Refresh dialog to show confirmation
                        },
                        child: const Icon(Icons.stop),
                      ),
                   ] else ...[
                      const Icon(Icons.check_circle_outline, color: AppColors.primary, size: 48),
                      const SizedBox(height: 16),
                      const Text("Recording Finished", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context); // Discard
                            },
                            child: const Text("Discard", style: TextStyle(color: Colors.white60)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                            onPressed: () async {
                              Navigator.pop(context);
                              // Send Audio
                              String finalPath = recordedPath ?? filePath; 
                              // On mobile passing path in start() makes it use that.
                              // On web start() path is ignored, stop() returns the blob url.
                              
                              List<int> bytes;
                              try {
                                if (kIsWeb) {
                                   final response = await Dio().get(
                                     finalPath, 
                                     options: Options(responseType: ResponseType.bytes)
                                   );
                                   bytes = response.data;
                                } else {
                                   final file = File(finalPath);
                                   bytes = await file.readAsBytes();
                                }
                                _sendMessage(fileBytes: bytes, fileName: 'audio.m4a', mimeType: 'audio/m4a', type: MessageType.audio);
                              } catch(e) {
                                debugPrint("Error reading audio file: $e");
                                if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to read audio: $e')));
                                }
                              }
                            },
                            child: const Text("Send", style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                   ]
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Media Logic ---
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      _sendMessage(fileBytes: bytes, fileName: file.name, mimeType: file.mimeType, type: MessageType.image);
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
       final bytes = await file.readAsBytes();
      _sendMessage(fileBytes: bytes, fileName: file.name, mimeType: file.mimeType, type: MessageType.video);
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 60,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(widget.otherUserAvatar),
            ),
            const SizedBox(width: 12),
            Text(widget.otherUserName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Container(decoration: const BoxDecoration(gradient: AppGradients.mainBackground)),
          Column(
            children: [
              Expanded(
                child: _errorMessage != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, color: Colors.red[300], size: 48),
                          const SizedBox(height: 16),
                          Text(_errorMessage!, style: const TextStyle(color: Colors.white)),
                          TextButton(
                            onPressed: _initializeChat,
                            child: const Text('Retry'),
                          )
                        ],
                      ),
                    )
                  : _chatId == null
                    ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                    : StreamBuilder<List<MessageModel>>(
                        stream: ref.read(chatRepositoryProvider).getMessages(_chatId!),
                        builder: (context, snapshot) {
                          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                          final messages = snapshot.data!;
                          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                          return ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(top: 100, bottom: 24, left: 16, right: 16),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];
                              final isMe = message.senderId != widget.otherUserId;
                              return _ChatBubble(message: message, isMe: isMe);
                            },
                          );
                        },
                      ),
              ),

              // Input Area
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // Video / Image Button
                      IconButton(
                        icon: const Icon(Icons.add, color: Colors.white),
                        onPressed: () {
                          _showMediaOptions(context);
                        },
                      ),
                      
                      // Text Field
                      Expanded(
                        child: GlassTextField(
                          controller: _messageController,
                          hintText: 'Type a message...',
                          onChanged: (val) {
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Send or Mic Button
                      GestureDetector(
                        onTap: () {
                           if (_messageController.text.trim().isNotEmpty) {
                             _onSendText();
                           } else {
                              // Start Audio Recording Flow
                              _startRecording();
                           }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _isRecording ? Colors.red : AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _messageController.text.isNotEmpty ? Icons.send : Icons.mic, 
                            color: Colors.white
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showMediaOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassContainer(
        padding: const EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
             _MediaOption(icon: Icons.image, label: 'Image', onTap: () { Navigator.pop(context); _pickImage(); }),
             _MediaOption(icon: Icons.videocam, label: 'Video', onTap: () { Navigator.pop(context); _pickVideo(); }),
          ],
        ),
      ),
    );
  }
}

class _MediaOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MediaOption({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 30, 
            backgroundColor: Colors.white24,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;

  const _ChatBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
            bottomRight: isMe ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             _buildContent(context),
             const SizedBox(height: 4),
             Text(
               "${message.createdAt.hour}:${message.createdAt.minute.toString().padLeft(2,'0')}",
               style: const TextStyle(color: Colors.white38, fontSize: 10),
             ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
        return Text(message.content, style: const TextStyle(color: Colors.white));
      case MessageType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(message.content, fit: BoxFit.cover),
        );
      case MessageType.video:
        return _VideoPlayerWidget(url: message.content);
      case MessageType.audio:
        return _AudioPlayerWidget(url: message.content);
    }
  }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String url;
  const _VideoPlayerWidget({required this.url});

  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const SizedBox(height: 150, width: 200, child: Center(child: CircularProgressIndicator()));
    }
    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: Stack(
        alignment: Alignment.center,
        children: [
          VideoPlayer(_controller),
          IconButton(
            icon: Icon(
              _controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
              color: Colors.white,
              size: 48,
            ),
            onPressed: () {
              setState(() {
                _controller.value.isPlaying ? _controller.pause() : _controller.play();
              });
            },
          ),
        ],
      ),
    );
  }
}

class _AudioPlayerWidget extends StatefulWidget {
  final String url;
  const _AudioPlayerWidget({required this.url});

  @override
  State<_AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<_AudioPlayerWidget> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
          onPressed: () async {
            if (_isPlaying) {
              await _player.pause();
              setState(() => _isPlaying = false);
            } else {
              await _player.play(UrlSource(widget.url)); // Use UrlSource for remote files
              setState(() => _isPlaying = true);
              _player.onPlayerComplete.listen((_) { 
                if(mounted) setState(() => _isPlaying = false); 
              });
            }
          },
        ),
        const Text('Audio Message', style: TextStyle(color: Colors.white)),
      ],
    );
  }
}
