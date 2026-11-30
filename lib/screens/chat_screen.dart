
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_model.dart';
import '../services/chat_services.dart';
import '../services/app_settings.dart';
import 'chat_room_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ChatService chatService = ChatService();

  bool isLoading = true;

  List<ChatModel> chats = [];

  String? errorMessage;

  static const Color primary = Color(0xff2855B8);

  static const Color darkBackground = Color(0xff101114);
  static const Color darkSurface = Color(0xff1A1B20);
  static const Color darkBorder = Color(0xff30323A);
  static const Color darkMuted = Color(0xff9DA3B0);

  static const Color lightBackground = Color(0xffF8F9FC);
  static const Color lightSurface = Colors.white;
  static const Color lightBorder = Color(0xffE5E8EF);
  static const Color lightMuted = Color(0xff7D879A);

  static const Color softBlueLight = Color(0xffE8EEFF);
  static const Color softBlueDark = Color(0xff202D50);

  @override
  void initState() {
    super.initState();
    loadChats();
  }

  bool _isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color _background(BuildContext context) {
    return _isDark(context) ? darkBackground : lightBackground;
  }

  Color _surface(BuildContext context) {
    return _isDark(context) ? darkSurface : lightSurface;
  }

  Color _text(BuildContext context) {
    return _isDark(context) ? Colors.white : const Color(0xff20243A);
  }

  Color _muted(BuildContext context) {
    return _isDark(context) ? darkMuted : lightMuted;
  }

  Color _border(BuildContext context) {
    return _isDark(context) ? darkBorder : lightBorder;
  }

  Color _softBlue(BuildContext context) {
    return _isDark(context) ? softBlueDark : softBlueLight;
  }

  String _textValue(
    AppSettings settings,
    String key,
    String indonesia,
    String english,
  ) {
    final result = settings.text(key);

    if (result == key) {
      return settings.language == 'en' ? english : indonesia;
    }

    return result;
  }

  Future<void> loadChats() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await chatService.getConversations();

      if (!mounted) return;

      setState(() {
        chats = result.map(ChatModel.fromMap).toList();
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      debugPrint('CHAT ERROR: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  String formatTime(DateTime? date) {
    if (date == null) {
      return '';
    }

    final now = DateTime.now();

    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    final background = _background(context);
    final surface = _surface(context);
    final textColor = _text(context);

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(
          _textValue(
            settings,
            'messages',
            'Pesan',
            'Messages',
          ),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: textColor,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        backgroundColor: surface,
        foregroundColor: textColor,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: isLoading
          ? _buildLoading(context, settings)
          : errorMessage != null
              ? _buildError(context, settings)
              : chats.isEmpty
                  ? _buildEmpty(context, settings)
                  : RefreshIndicator(
                      color: primary,
                      backgroundColor: surface,
                      onRefresh: loadChats,
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        itemCount: chats.length,
                        separatorBuilder: (_, __) {
                          return Divider(
                            height: 1,
                            indent: 85,
                            color: _border(context),
                          );
                        },
                        itemBuilder: (context, index) {
                          final chat = chats[index];

                          return _buildChatItem(
                            context,
                            settings,
                            chat,
                          );
                        },
                      ),
                    ),
    );
  }

  Widget _buildLoading(
    BuildContext context,
    AppSettings settings,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 25,
            height: 25,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _textValue(
              settings,
              'loading_messages',
              'Memuat pesan...',
              'Loading messages...',
            ),
            style: TextStyle(
              color: _muted(context),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(
    BuildContext context,
    AppSettings settings,
  ) {
    final textColor = _text(context);
    final mutedColor = _muted(context);
    final softBlue = _softBlue(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: softBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _textValue(
                settings,
                'no_conversations',
                'Belum ada percakapan',
                'No conversations yet',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _textValue(
                settings,
                'start_conversation',
                'Mulai percakapan dengan penjual.',
                'Start a conversation with a seller.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedColor,
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    AppSettings settings,
  ) {
    final textColor = _text(context);
    final mutedColor = _muted(context);
    final softBlue = _softBlue(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: softBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                color: primary,
                size: 29,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              _textValue(
                settings,
                'chat_load_error',
                'Pesan tidak dapat dimuat',
                'Messages could not be loaded',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              errorMessage ?? 'Terjadi masalah saat mengambil percakapan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedColor,
                fontSize: 11,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: loadChats,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _textValue(
                  settings,
                  'try_again',
                  'Coba lagi',
                  'Try again',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatItem(
    BuildContext context,
    AppSettings settings,
    ChatModel chat,
  ) {
    final textColor = _text(context);
    final mutedColor = _muted(context);
    final softBlue = _softBlue(context);
    final surface = _surface(context);

    final sellerName = chat.name.trim().isNotEmpty
        ? chat.name
        : _textValue(
            settings,
            'seller',
            'Penjual',
            'Seller',
          );

    final lastMessage = chat.lastMessage.trim().isNotEmpty
        ? chat.lastMessage
        : _textValue(
            settings,
            'start_conversation',
            'Mulai percakapan',
            'Start a conversation',
          );

    return Material(
      color: surface,
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) {
                return ChatRoomScreen(
                  conversationId: chat.conversationId,
                  userName: sellerName,
                );
              },
            ),
          );

          if (!mounted) return;

          await loadChats();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 10,
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: softBlue,
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: chat.avatarUrl != null &&
                        chat.avatarUrl!.trim().isNotEmpty
                    ? Image.network(
                        chat.avatarUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return const Icon(
                            Icons.person_rounded,
                            color: primary,
                            size: 27,
                          );
                        },
                      )
                    : const Icon(
                        Icons.person_rounded,
                        color: primary,
                        size: 27,
                      ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            sellerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatTime(chat.lastMessageAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: mutedColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 11.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
