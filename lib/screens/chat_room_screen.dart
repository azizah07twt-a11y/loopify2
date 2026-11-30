import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import '../services/chat_services.dart';

class ChatRoomScreen extends StatefulWidget {
  final String conversationId;
  final String userName;
  final Product? product;

  const ChatRoomScreen({
    super.key,
    required this.conversationId,
    required this.userName,
    this.product,
  });

  @override
  State<ChatRoomScreen> createState() =>
      _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final ChatService chatService = ChatService();

  final TextEditingController messageController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final SupabaseClient supabase =
      Supabase.instance.client;

  List<Map<String, dynamic>> messages = [];

  RealtimeChannel? channel;

  bool isLoading = true;
  bool isSending = false;

  String? currentUserId;
  String? errorMessage;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    initializeChat();
  }

  // ============================================================
  // INITIALIZE CHAT
  // ============================================================

  Future<void> initializeChat() async {
    try {
      final user = supabase.auth.currentUser;

      // ----------------------------------------------------------
      // CEK LOGIN
      // ----------------------------------------------------------

      if (user == null) {
        if (!mounted) return;

        setState(() {
          isLoading = false;
          errorMessage =
              'Kamu harus login terlebih dahulu untuk membuka chat.';
        });

        return;
      }

      // ----------------------------------------------------------
      // CEK CONVERSATION ID
      // ----------------------------------------------------------

      if (widget.conversationId.trim().isEmpty) {
        if (!mounted) return;

        setState(() {
          isLoading = false;
          errorMessage =
              'Conversation ID tidak ditemukan.';
        });

        return;
      }

      currentUserId = user.id;

      debugPrint(
        'CHAT USER ID: ${user.id}',
      );

      debugPrint(
        'CHAT CONVERSATION ID: ${widget.conversationId}',
      );

      // ----------------------------------------------------------
      // LOAD MESSAGE
      // ----------------------------------------------------------

      await loadMessages();

      // ----------------------------------------------------------
      // REALTIME
      // ----------------------------------------------------------

      if (!mounted) return;

      listenMessages();
    } catch (e, stackTrace) {
      debugPrint(
        'INITIALIZE CHAT ERROR: $e',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Gagal membuka chat: $e';
      });
    }
  }

  // ============================================================
  // LOAD MESSAGES
  // ============================================================

  Future<void> loadMessages() async {
    try {
      final conversationId =
          widget.conversationId.trim();

      if (conversationId.isEmpty) {
        throw Exception(
          'Conversation ID kosong.',
        );
      }

      final result =
          await chatService.getMessages(
        conversationId,
      );

      if (!mounted) return;

      setState(() {
        messages =
            List<Map<String, dynamic>>.from(
          result,
        );

        isLoading = false;
      });

      scrollToBottom();
    } catch (e, stackTrace) {
      debugPrint(
        'LOAD MESSAGES ERROR: $e',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Gagal mengambil pesan: $e';
      });
    }
  }

  // ============================================================
  // REALTIME MESSAGE
  // ============================================================

  void listenMessages() {
    try {
      final conversationId =
          widget.conversationId.trim();

      if (conversationId.isEmpty) {
        return;
      }

      channel = chatService.listenToMessages(
        conversationId,
        (message) {
          if (!mounted) return;

          final messageId =
              message['id']?.toString();

          final alreadyExists =
              messages.any(
            (item) {
              final existingId =
                  item['id']?.toString();

              if (messageId == null) {
                return false;
              }

              return existingId == messageId;
            },
          );

          if (alreadyExists) {
            return;
          }

          setState(() {
            messages.add(
              Map<String, dynamic>.from(
                message,
              ),
            );
          });

          scrollToBottom();
        },
      );
    } catch (e) {
      debugPrint(
        'LISTEN MESSAGE ERROR: $e',
      );
    }
  }

  // ============================================================
  // SCROLL
  // ============================================================

  void scrollToBottom() {
    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (!mounted) return;

      if (!scrollController.hasClients) {
        return;
      }

      scrollController.animateTo(
        scrollController.position
            .maxScrollExtent,
        duration:
            const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  Future<void> sendMessage() async {
    final text =
        messageController.text.trim();

    if (text.isEmpty) {
      return;
    }

    if (isSending) {
      return;
    }

    // ----------------------------------------------------------
    // CEK USER
    // ----------------------------------------------------------

    final user =
        supabase.auth.currentUser;

    if (user == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Kamu harus login terlebih dahulu.',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );

      return;
    }

    // ----------------------------------------------------------
    // CEK CONVERSATION
    // ----------------------------------------------------------

    final conversationId =
        widget.conversationId.trim();

    if (conversationId.isEmpty) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Conversation tidak ditemukan.',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );

      return;
    }

    setState(() {
      isSending = true;
    });

    try {
      debugPrint(
        'SEND MESSAGE',
      );

      debugPrint(
        'USER: ${user.id}',
      );

      debugPrint(
        'CONVERSATION: $conversationId',
      );

      await chatService.sendMessage(
        conversationId: conversationId,
        message: text,
      );

      messageController.clear();

      scrollToBottom();
    } catch (e, stackTrace) {
      debugPrint(
        'SEND MESSAGE ERROR: $e',
      );

      debugPrint(
        stackTrace.toString(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengirim pesan: $e',
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        isSending = false;
      });
    }
  }

  // ============================================================
  // FORMAT MESSAGE
  // ============================================================

  String getMessageText(
    Map<String, dynamic> message,
  ) {
    final value =
        message['message'];

    if (value == null) {
      return '';
    }

    return value.toString();
  }

  // ============================================================
  // CHECK MESSAGE OWNER
  // ============================================================

  bool isMyMessage(
    Map<String, dynamic> message,
  ) {
    final senderId =
        message['sender_id']?.toString();

    final userId =
        currentUserId;

    if (senderId == null ||
        senderId.isEmpty) {
      return false;
    }

    if (userId == null ||
        userId.isEmpty) {
      return false;
    }

    return senderId == userId;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    try {
      channel?.unsubscribe();
    } catch (e) {
      debugPrint(
        'CHANNEL DISPOSE ERROR: $e',
      );
    }

    messageController.dispose();
    scrollController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xffF3F5FA),

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,

        titleSpacing: 0,

        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor:
                  const Color(0xffE8EEFF),
              child: const Icon(
                Icons.person_rounded,
                color: Color(0xff2855B8),
                size: 20,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                widget.userName.isNotEmpty
                    ? widget.userName
                    : 'Penjual',
                maxLines: 1,
                overflow:
                    TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight:
                      FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: Column(
        children: [
          Expanded(
            child: _buildMessageArea(),
          ),

          // ======================================================
          // INPUT
          // ======================================================

          if (errorMessage == null)
            _buildMessageInput(),
        ],
      ),
    );
  }

  // ============================================================
  // MESSAGE AREA
  // ============================================================

  Widget _buildMessageArea() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xff2855B8),
        ),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding:
              const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration:
                    BoxDecoration(
                  color:
                      const Color(
                    0xffE8EEFF,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                ),
                child: const Icon(
                  Icons
                      .chat_bubble_outline_rounded,
                  color:
                      Color(0xff2855B8),
                  size: 27,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Chat tidak dapat dibuka',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight:
                      FontWeight.w800,
                  color:
                      Color(0xff20243A),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                errorMessage!,
                textAlign:
                    TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color:
                      Color(0xff7B8495),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 18),

              ElevatedButton(
                onPressed: () {
                  setState(() {
                    errorMessage = null;
                    isLoading = true;
                  });

                  initializeChat();
                },
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(
                    0xff2855B8,
                  ),
                  foregroundColor:
                      Colors.white,
                  elevation: 0,
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),
                  ),
                ),
                child: const Text(
                  'Coba lagi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (messages.isEmpty) {
      return const Center(
        child: Padding(
          padding:
              EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                Icons
                    .chat_bubble_outline_rounded,
                color:
                    Color(0xffA0A7B5),
                size: 42,
              ),
              SizedBox(height: 12),
              Text(
                'Belum ada pesan',
                style: TextStyle(
                  color:
                      Color(0xff20243A),
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w700,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Mulai percakapan dengan penjual.',
                textAlign:
                    TextAlign.center,
                style: TextStyle(
                  color:
                      Color(0xff7B8495),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller:
          scrollController,

      padding:
          const EdgeInsets.fromLTRB(
        16,
        18,
        16,
        20,
      ),

      itemCount:
          messages.length,

      itemBuilder:
          (context, index) {
        final item =
            messages[index];

        final isMine =
            isMyMessage(item);

        final messageText =
            getMessageText(item);

        if (messageText.isEmpty) {
          return const SizedBox
              .shrink();
        }

        return Align(
          alignment: isMine
              ? Alignment.centerRight
              : Alignment.centerLeft,

          child: Container(
            constraints:
                const BoxConstraints(
              maxWidth: 280,
            ),

            margin:
                const EdgeInsets.only(
              bottom: 8,
            ),

            padding:
                const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),

            decoration:
                BoxDecoration(
              color: isMine
                  ? const Color(
                      0xff2855B8,
                    )
                  : Colors.white,

              borderRadius:
                  BorderRadius.only(
                topLeft:
                    const Radius.circular(
                  17,
                ),
                topRight:
                    const Radius.circular(
                  17,
                ),
                bottomLeft:
                    Radius.circular(
                  isMine ? 17 : 5,
                ),
                bottomRight:
                    Radius.circular(
                  isMine ? 5 : 17,
                ),
              ),

              boxShadow: isMine
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(
                          0.025,
                        ),
                        blurRadius: 5,
                        offset:
                            const Offset(
                          0,
                          2,
                        ),
                      ),
                    ],
            ),

            child: Text(
              messageText,

              style: TextStyle(
                color: isMine
                    ? Colors.white
                    : const Color(
                        0xff20243A,
                      ),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // MESSAGE INPUT
  // ============================================================

  Widget _buildMessageInput() {
    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        12,
        8,
        12,
        12,
      ),

      decoration:
          const BoxDecoration(
        color: Colors.white,
      ),

      child: SafeArea(
        top: false,

        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller:
                    messageController,

                textInputAction:
                    TextInputAction.send,

                onSubmitted:
                    (_) => sendMessage(),

                decoration:
                    InputDecoration(
                  hintText:
                      'Tulis pesan...',

                  hintStyle:
                      const TextStyle(
                    color:
                        Color(0xff9AA1AF),
                    fontSize: 12,
                  ),

                  filled: true,

                  fillColor:
                      const Color(
                    0xffF1F3F8,
                  ),

                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      24,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),

                  contentPadding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            SizedBox(
              width: 46,
              height: 46,

              child: Material(
                color:
                    isSending
                        ? const Color(
                            0xff9AA9D5,
                          )
                        : const Color(
                            0xff2855B8,
                          ),

                shape:
                    const CircleBorder(),

                child: InkWell(
                  customBorder:
                      const CircleBorder(),

                  onTap: isSending
                      ? null
                      : sendMessage,

                  child: isSending
                      ? const Padding(
                          padding:
                              EdgeInsets.all(
                            13,
                          ),
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color:
                                Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons
                              .send_rounded,
                          color:
                              Colors.white,
                          size: 19,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}