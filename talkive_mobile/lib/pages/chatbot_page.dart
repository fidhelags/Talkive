import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/chatbot_service.dart';
import '../core/app_colors.dart';

class ChatbotPage extends StatefulWidget {
  final int userId;

  const ChatbotPage({Key? key, required this.userId}) : super(key: key);

  @override
  _ChatbotPageState createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final ChatbotService _chatbotService = ChatbotService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  String _selectedMode = 'general';
  String _selectedLanguage = 'English';

  int get _currentUserId => widget.userId;
  int? get _currentTutorId => null;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final history = await _chatbotService.fetchHistory(
        userId: _currentUserId,
        tutorId: _currentTutorId,
      );
      setState(() {
        _messages = history;
        if (_messages.isEmpty) {
          _messages.add({
            'sender': 'bot',
            'text':
                'Hello! I am your AI Learning Assistant. How can I help you practice today?',
          });
        }
      });
      _scrollToBottom();
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      _isLoading = true;
    });
    _messageController.clear();
    _scrollToBottom();

    try {
      final reply = await _chatbotService.sendMessage(
        message: text,
        mode: _selectedMode,
        language: _selectedLanguage,
        userId: _currentUserId,
        tutorId: _currentTutorId,
      );
      setState(() {
        _messages.add({'sender': 'bot', 'text': reply});
      });
    } catch (e) {
      setState(() {
        _messages.add({'sender': 'bot', 'text': 'Maaf, sistem sedang sibuk.'});
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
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

  // --- OPSI BAHASA ---
  final List<Map<String, String>> _languageOptions = [
    {'value': 'English', 'label': '🇬🇧 English'},
    {'value': 'Indonesia', 'label': '🇮🇩 Indonesian'},
    {'value': 'Japanese', 'label': '🇯🇵 Japanese'},
    {'value': 'Korean', 'label': '🇰🇷 Korean'},
    {'value': 'Chinese', 'label': '🇨🇳 Chinese'},
    {'value': 'French', 'label': '🇫🇷 French'},
    {'value': 'German', 'label': '🇩🇪 German'},
    {'value': 'Spanish', 'label': '🇪🇸 Spanish'},
  ];

  // --- OPSI MODE (Simulasi OptGroup) ---
  List<DropdownMenuItem<String>> _buildModeDropdownItems() {
    return [
      const DropdownMenuItem(value: 'general', child: Text('💬 General Chat')),

      // Header Student (Tidak bisa diklik)
      const DropdownMenuItem(
        value: 'header_student',
        enabled: false,
        child: Text(
          '👨‍🎓 For Student',
          style: TextStyle(
            color: AppColors.textGray,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
      const DropdownMenuItem(
        value: 'roleplay',
        child: Text('   🎭 Roleplay Partner'),
      ),
      const DropdownMenuItem(
        value: 'grammar',
        child: Text('   📝 Grammar Checker'),
      ),
      const DropdownMenuItem(
        value: 'vocabulary',
        child: Text('   🧩 Vocabulary Builder'),
      ),

      // Header Tutor (Tidak bisa diklik)
      const DropdownMenuItem(
        value: 'header_tutor',
        enabled: false,
        child: Text(
          '👩‍🏫 For Tutor',
          style: TextStyle(
            color: AppColors.textGray,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
      const DropdownMenuItem(
        value: 'lesson_plan',
        child: Text('   📚 Lesson Plan Gen'),
      ),
      const DropdownMenuItem(
        value: 'task_generator',
        child: Text('   📋 Task Generator'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark, // Tema Background Aplikasi
      appBar: AppBar(
        backgroundColor: AppColors.dark,
        elevation: 0,
        title: const Text(
          'AI Assistant',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () async {
              await _chatbotService.clearHistory(
                userId: _currentUserId,
                tutorId: _currentTutorId,
              );
              _loadHistory();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // --- BAGIAN SETTINGS (Dropdown) ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface, // Kotak dropdown sesuai surface theme
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.dark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        dropdownColor:
                            AppColors.surface, // Warna pop-up dropdown
                        iconEnabledColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                        value: _selectedLanguage,
                        items: _languageOptions.map((lang) {
                          return DropdownMenuItem(
                            value: lang['value'],
                            child: Text(lang['label']!),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => _selectedLanguage = val!),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.dark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        dropdownColor: AppColors.surface,
                        iconEnabledColor: Colors.white,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                        value: _selectedMode,
                        items: _buildModeDropdownItems(),
                        onChanged: (val) {
                          // Cegah kalau tidak sengaja ter-trigger pada header (meskipun sudah di-disable)
                          if (val != null && !val.startsWith('header_')) {
                            setState(() => _selectedMode = val);
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- BAGIAN LIST CHAT ---
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['sender'] == 'user';
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isUser
                          ? AppColors.orange
                          : AppColors.surface, // Warna Bubble
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: isUser
                            ? const Radius.circular(20)
                            : const Radius.circular(4),
                        bottomRight: isUser
                            ? const Radius.circular(4)
                            : const Radius.circular(20),
                      ),
                    ),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    child: isUser
                        ? Text(
                            msg['text'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          )
                        : MarkdownBody(
                            data: msg['text'],
                            styleSheet: MarkdownStyleSheet(
                              p: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                height: 1.5,
                              ),
                              strong: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                              listBullet: const TextStyle(color: Colors.white),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),

          // Indikator Loading
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: AppColors.orange,
                  strokeWidth: 2,
                ),
              ),
            ),

          // --- BAGIAN INPUT TEXT ---
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            decoration: BoxDecoration(
              color: AppColors.dark,
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.05)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      hintStyle: const TextStyle(color: AppColors.textGray),
                      filled: true,
                      fillColor: AppColors.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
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
