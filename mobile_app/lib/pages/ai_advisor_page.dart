import 'package:flutter/material.dart';

import '../models/analysis_response.dart';
import '../services/api_service.dart';
import '../widgets/shared_widgets.dart';

class AdvisorMessage {
  final String sender;
  final String message;
  final String? sourceMode;

  const AdvisorMessage({
    required this.sender,
    required this.message,
    this.sourceMode,
  });
}

class AIAdvisorPage extends StatefulWidget {
  final AnalysisResponse? analysis;

  const AIAdvisorPage({super.key, required this.analysis});

  @override
  State<AIAdvisorPage> createState() => _AIAdvisorPageState();
}

class _AIAdvisorPageState extends State<AIAdvisorPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<AdvisorMessage> _messages = [];

  bool _isSending = false;

  @override
  void initState() {
    super.initState();

    _messages.add(
      const AdvisorMessage(
        sender: 'ai',
        message: 'Halo! Saya AI Advisor Yaboo Kopi. Silakan ajukan pertanyaan seputar penjualan, kebutuhan bahan, dan perencanaan pengadaan.',
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final question = _messageController.text.trim();

    if (question.length < 3 || _isSending) return;

    setState(() {
      _messages.add(AdvisorMessage(sender: 'user', message: question));
      _isSending = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final response = await ApiService.sendAdvisorQuestion(
        question: question,
        analysisContext: widget.analysis,
      );

      if (!mounted) return;

      setState(() {
        _messages.add(
          AdvisorMessage(
            sender: 'ai',
            message: response.jawaban,
            sourceMode: response.modeSumber,
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          AdvisorMessage(
            sender: 'error',
            message: 'Pertanyaan belum berhasil diproses oleh backend.\n$e',
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
        _scrollToBottom();
      }
    }
  }

  Widget _buildMessageBubble(AdvisorMessage message) {
    final isUser = message.sender == 'user';
    final isError = message.sender == 'error';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isError
                    ? const Color(0xFFFFEEEE)
                    : const Color(0xFFFCEFE5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isError ? Icons.error_outline : Icons.auto_awesome,
                color: isError ? dangerColor : primaryColor,
                size: 19,
              ),
            ),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: isUser
                    ? primaryColor
                    : isError
                    ? const Color(0xFFFFEEEE)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: isUser
                    ? null
                    : Border.all(
                        color: isError ? const Color(0xFFFFCCCC) : borderColor,
                      ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.message,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: isUser
                          ? Colors.white
                          : isError
                          ? dangerColor
                          : textColor,
                    ),
                  ),
                  if (message.sourceMode != null &&
                      message.sourceMode!.isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: sourceLabel(message.sourceMode!),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 43),
        ],
      ),
    );
  }

  Widget _buildSuggestion(String text) {
    return InkWell(
      onTap: _isSending
          ? null
          : () {
              _messageController.text = text;
              _messageController.selection = TextSelection.fromPosition(
                TextPosition(offset: text.length),
              );
            },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 11, color: textColor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Advisor',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Asisten bisnis berbasis backend Yaboo Kopi.',
                  style: TextStyle(fontSize: 13, color: mutedColor),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCEFE5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 9,
                        color: _isSending ? warningColor : successColor,
                      ),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text(
                          'Yaboo AI Assistant',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                      Text(
                        _isSending ? 'PROCESSING' : 'API CONNECTED',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Icon(
                      widget.analysis != null
                          ? Icons.check_circle
                          : Icons.info_outline,
                      size: 14,
                      color: widget.analysis != null
                          ? successColor
                          : mutedColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.analysis != null
                            ? 'Konteks analisis POS tersedia untuk AI.'
                            : 'Belum ada konteks analisis POS.',
                        style: const TextStyle(fontSize: 10, color: mutedColor),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: borderColor),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          if (_messages.length == 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Coba tanyakan sesuatu',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildSuggestion('Bagaimana kondisi stok saya?'),
                      _buildSuggestion(
                        'Bagaimana cara meningkatkan penjualan?',
                      ),
                      _buildSuggestion('Apa yang perlu saya evaluasi?'),
                    ],
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    enabled: !_isSending,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: 'Tanyakan sesuatu tentang bisnis kamu...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: mutedColor,
                      ),
                      filled: true,
                      fillColor: backgroundColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: borderColor),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: primaryColor),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 46,
                  width: 46,
                  child: IconButton(
                    onPressed: _isSending ? null : _sendMessage,
                    style: IconButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFFFC7A6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 19),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
