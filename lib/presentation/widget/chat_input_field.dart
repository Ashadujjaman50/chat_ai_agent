import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/constans/app_colors.dart';
import '../../core/constans/app_strings.dart';

class ChatInputField extends StatefulWidget {
  final void Function(String text) onSend;
  final bool isLoading;
  final String? hintText;
  final IconData? sendIcon;

  const ChatInputField({
    super.key,
    required this.onSend,
    required this.isLoading,
    this.hintText,
    this.sendIcon,
  });

  @override
  State<ChatInputField> createState() => _ChatInputFieldState();
}

class _ChatInputFieldState extends State<ChatInputField> {
  final TextEditingController _controller = TextEditingController();
  bool _isTyping = false;
  final SpeechToText _speechToText = SpeechToText();
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
    _initSpeech();
  }

  void _initSpeech() async {
    try {
      await _speechToText.initialize();
      setState(() {});
    } catch (e) {
      debugPrint("Speech recognition error: $e");
    }
  }

  void _startListening() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      await _speechToText.listen(onResult: _onSpeechResult);
      setState(() {
        _isListening = true;
      });
    }
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {
      _isListening = false;
    });
  }

  void _onSpeechResult(result) {
    if (result.recognizedWords.isNotEmpty) {
      _controller.text = result.recognizedWords;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }
    if (result.finalResult) {
      setState(() {
        _isListening = false;
      });
    }
  }

  void _onTextChanged() {
    final isTyping = _controller.text.trim().isNotEmpty;
    if (isTyping != _isTyping) {
      setState(() {
        _isTyping = isTyping;
      });
    }
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isLoading) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              IconButton(
                icon: Icon(Icons.attach_file, color: Colors.grey[500]),
                onPressed: () {},
              ),
              Container(
                height: 24,
                width: 1,
                color: Colors.grey[300],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !widget.isLoading,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 4,
                  minLines: 1,
                  onSubmitted: (_) => _handleSend(),
                  decoration: const InputDecoration(
                    hintText: 'Message',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              IconButton(
                icon: Icon(Icons.sentiment_satisfied_alt, color: Colors.grey[500]),
                onPressed: () {},
              ),
              GestureDetector(
                onTap: () {
                  if (_isTyping) {
                    _handleSend();
                  } else {
                    if (_isListening) {
                      _stopListening();
                    } else {
                      _startListening();
                    }
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: widget.isLoading
                        ? Colors.grey.shade300
                        : (_isListening ? Colors.red : AppColors.primary),
                    shape: BoxShape.circle,
                  ),
                  child: widget.isLoading
                      ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Icon(
                    _isTyping
                        ? Icons.send_rounded
                        : (_isListening ? Icons.stop : Icons.mic),
                    color: Colors.white,
                    size: 20,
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