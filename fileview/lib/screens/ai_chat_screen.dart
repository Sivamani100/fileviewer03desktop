import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_theme.dart';
import '../services/ai_service.dart';

class AiChatScreen extends StatefulWidget {
  final String? pdfPath;
  final String? initialText;
  const AiChatScreen({super.key, this.pdfPath, this.initialText});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  List<String> _attachedPdfs = [];
  int _dotsCount = 1;
  late final _dotTimer;

  @override
  void initState() {
    super.initState();
    _dotTimer = Stream.periodic(const Duration(milliseconds: 500)).listen((_) {
      if (_isTyping && mounted) setState(() => _dotsCount = (_dotsCount % 3) + 1);
    });
    if (widget.pdfPath != null) {
      _attachedPdfs.add(widget.pdfPath!);
      String welcomeMessage = "I've loaded **${widget.pdfPath!.split('/').last}** into context.";
      
      if (widget.initialText != null) {
        welcomeMessage += "\n\nYou selected: *\"${widget.initialText}\"*";
        _controller.text = "Explain this selected text";
      } else {
        welcomeMessage += "\n\nAsk me anything about it — I can summarize, explain, or answer specific questions.";
      }

      _messages.add(ChatMessage(
        role: MessageRole.assistant,
        content: welcomeMessage,
      ));
    } else {
      _messages.add(ChatMessage(
        role: MessageRole.assistant,
        content: "Hello! I'm **PureAI**, powered by **Gemma 4** via NVIDIA.\n\nUpload a PDF using the 📎 button and ask me anything about it!",
      ));
    }
  }

  @override
  void dispose() {
    _dotTimer.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );

    if (result != null) {
      setState(() {
        _attachedPdfs.addAll(result.paths.whereType<String>());
      });
    }
  }

  void _sendMessage() {
    if (_controller.text.trim().isEmpty) return;

    final userMessage = _controller.text;
    setState(() {
      _messages.add(ChatMessage(role: MessageRole.user, content: userMessage));
      _controller.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    // Real AI integration attempt
    setState(() => _isTyping = true);
    
    // In a real app, we would extract text from PDFs here.
    // For now, we pass the path info.
    AiService.getResponse(userMessage, _attachedPdfs).then((response) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            role: MessageRole.assistant,
            content: response,
          ));
        });
        _scrollToBottom();
      }
    }).catchError((e) {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            role: MessageRole.assistant,
            content: "Sorry, I encountered an error: $e",
          ));
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.purple, Colors.blue, Colors.teal],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PureAI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Gemma 4 · NVIDIA', style: TextStyle(fontSize: 10, color: AppTheme.greyAccent)),
              ],
            ),
          ],
        ),
        actions: [
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: 16, height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => setState(() => _messages.clear()),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Text('Start a conversation...', style: TextStyle(color: AppTheme.greyAccent)),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
                  ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.only(left: 24, bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Thinking${'.' * _dotsCount}',
                    style: const TextStyle(color: AppTheme.greyAccent, fontSize: 13),
                  ),
                ],
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.role == MessageRole.user;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.purple, Colors.blue]),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: message.content));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard'), duration: Duration(seconds: 1)),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isUser
                      ? const Color(0xFF2563EB)
                      : Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: SelectableText(
                  message.content,
                  style: TextStyle(
                    color: isUser ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                    height: 1.5,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 10),
            const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFF6B7280),
              child: Icon(Icons.person, size: 18, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: AppTheme.greyAccent.withOpacity(0.1))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_attachedPdfs.isNotEmpty)
            Container(
              height: 44,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _attachedPdfs.length,
                itemBuilder: (context, index) => Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.redPdf.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.redPdf.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.picture_as_pdf, size: 14, color: AppTheme.redPdf),
                      const SizedBox(width: 6),
                      Text(
                        _attachedPdfs[index].split('/').last,
                        style: const TextStyle(fontSize: 11, color: AppTheme.redPdf, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => setState(() => _attachedPdfs.removeAt(index)),
                        child: const Icon(Icons.close_rounded, size: 14, color: AppTheme.redPdf),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.attach_file_rounded, color: AppTheme.greyAccent),
                onPressed: _isTyping ? null : _pickFiles,
              ),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.greyAccent.withOpacity(0.15)),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: 'Message PureAI...',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                    onSubmitted: _isTyping ? null : (_) => _sendMessage(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  gradient: _isTyping
                      ? null
                      : const LinearGradient(colors: [Colors.purple, Colors.blue]),
                  color: _isTyping ? AppTheme.greyAccent.withOpacity(0.3) : null,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    _isTyping ? Icons.stop_rounded : Icons.arrow_upward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: _isTyping ? null : _sendMessage,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum MessageRole { user, assistant }

class ChatMessage {
  final MessageRole role;
  final String content;

  ChatMessage({required this.role, required this.content});
}
