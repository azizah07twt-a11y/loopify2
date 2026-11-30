import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  final SupabaseClient supabase =
      Supabase.instance.client;

  // ============================================================
  // CURRENT USER
  // ============================================================

  User get currentUser {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception(
        'Kamu belum login. Silakan login terlebih dahulu.',
      );
    }

    return user;
  }

  // ============================================================
  // GET OR CREATE CONVERSATION
  // ============================================================

  Future<String> getOrCreateConversation(
    String otherUserId,
  ) async {
    final user = currentUser;

    final myUserId = user.id;

    final sellerId = otherUserId.trim();

    if (sellerId.isEmpty) {
      throw Exception(
        'ID penjual tidak ditemukan.',
      );
    }

    if (sellerId == myUserId) {
      throw Exception(
        'Kamu tidak dapat membuka chat dengan akun sendiri.',
      );
    }

    try {
      // ========================================================
      // 1. AMBIL SEMUA CONVERSATION MILIK USER SEKARANG
      // ========================================================

      final myMemberships = await supabase
          .from('conversation_members')
          .select('conversation_id')
          .eq('user_id', myUserId);

      final myConversationIds =
          List<Map<String, dynamic>>.from(
        myMemberships,
      )
              .map(
                (item) =>
                    item['conversation_id']
                        ?.toString(),
              )
              .whereType<String>()
              .where(
                (id) => id.isNotEmpty,
              )
              .toList();

      // ========================================================
      // 2. CEK APAKAH SUDAH ADA CHAT DENGAN SELLER
      // ========================================================

      if (myConversationIds.isNotEmpty) {
        for (final conversationId
            in myConversationIds) {
          final sellerMembership =
              await supabase
                  .from('conversation_members')
                  .select('conversation_id')
                  .eq(
                    'conversation_id',
                    conversationId,
                  )
                  .eq(
                    'user_id',
                    sellerId,
                  )
                  .maybeSingle();

          if (sellerMembership != null) {
            return conversationId;
          }
        }
      }

      // ========================================================
      // 3. BELUM ADA CHAT
      //    BUAT CONVERSATION BARU
      // ========================================================

      final conversationResponse =
          await supabase
              .from('conversations')
              .insert({})
              .select('id')
              .single();

      final conversationId =
          conversationResponse['id']
              ?.toString();

      if (conversationId == null ||
          conversationId.isEmpty) {
        throw Exception(
          'Gagal membuat conversation.',
        );
      }

      // ========================================================
      // 4. TAMBAHKAN USER KE CONVERSATION
      // ========================================================

      await supabase
          .from('conversation_members')
          .insert([
        {
          'conversation_id':
              conversationId,
          'user_id': myUserId,
        },
        {
          'conversation_id':
              conversationId,
          'user_id': sellerId,
        },
      ]);

      return conversationId;
    } catch (e) {
      // Jangan sembunyikan error asli
      // supaya gampang debugging.

      print(
        'GET OR CREATE CONVERSATION ERROR: $e',
      );

      rethrow;
    }
  }

  // ============================================================
  // GET MESSAGES
  // ============================================================

  Future<List<Map<String, dynamic>>>
      getMessages(
    String conversationId,
  ) async {
    final user = currentUser;

    final id = conversationId.trim();

    if (id.isEmpty) {
      throw Exception(
        'Conversation ID kosong.',
      );
    }

    // ========================================================
    // CEK USER ADALAH MEMBER CONVERSATION
    // ========================================================

    final membership = await supabase
        .from('conversation_members')
        .select('conversation_id')
        .eq(
          'conversation_id',
          id,
        )
        .eq(
          'user_id',
          user.id,
        )
        .maybeSingle();

    if (membership == null) {
      throw Exception(
        'Kamu bukan anggota conversation ini.',
      );
    }

    // ========================================================
    // AMBIL PESAN
    // ========================================================

    final response = await supabase
        .from('messages')
        .select(
          'id, conversation_id, sender_id, message, created_at',
        )
        .eq(
          'conversation_id',
          id,
        )
        .order(
          'created_at',
          ascending: true,
        );

    return List<Map<String, dynamic>>.from(
      response,
    );
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  Future<void> sendMessage({
    required String conversationId,
    required String message,
  }) async {
    final user = currentUser;

    final id = conversationId.trim();

    final text = message.trim();

    if (id.isEmpty) {
      throw Exception(
        'Conversation ID kosong.',
      );
    }

    if (text.isEmpty) {
      return;
    }

    // ========================================================
    // CEK MEMBER
    // ========================================================

    final membership = await supabase
        .from('conversation_members')
        .select('conversation_id')
        .eq(
          'conversation_id',
          id,
        )
        .eq(
          'user_id',
          user.id,
        )
        .maybeSingle();

    if (membership == null) {
      throw Exception(
        'Kamu bukan anggota conversation ini.',
      );
    }

    // ========================================================
    // INSERT MESSAGE
    // ========================================================

    await supabase
        .from('messages')
        .insert({
      'conversation_id': id,
      'sender_id': user.id,
      'message': text,
    });

    // ========================================================
    // UPDATE LAST MESSAGE
    // ========================================================

    try {
      await supabase
          .from('conversations')
          .update({
        'last_message': text,
        'last_message_at':
            DateTime.now()
                .toUtc()
                .toIso8601String(),
      })
          .eq(
        'id',
        id,
      );
    } catch (e) {
      // Pesan sudah berhasil terkirim.
      // Kalau update preview gagal, jangan
      // bikin pengiriman pesan dianggap gagal.

      print(
        'UPDATE CONVERSATION PREVIEW ERROR: $e',
      );
    }
  }

  // ============================================================
  // REALTIME
  // ============================================================

  RealtimeChannel listenToMessages(
    String conversationId,
    void Function(
      Map<String, dynamic> message,
    ) onMessage,
  ) {
    final id = conversationId.trim();

    if (id.isEmpty) {
      throw Exception(
        'Conversation ID kosong.',
      );
    }

    final channel =
        supabase.channel(
      'chat_$id',
    );

    channel
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter:
              PostgresChangeFilter(
            type:
                PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: id,
          ),
          callback: (payload) {
            final data =
                Map<String, dynamic>.from(
              payload.newRecord,
            );

            onMessage(data);
          },
        )
        .subscribe();

    return channel;
  }

  // ============================================================
  // GET CONVERSATIONS
  // ============================================================

  Future<List<Map<String, dynamic>>>
      getConversations() async {
    final user = currentUser;

    final memberships = await supabase
        .from('conversation_members')
        .select('conversation_id')
        .eq(
          'user_id',
          user.id,
        );

    final conversationIds =
        List<Map<String, dynamic>>.from(
      memberships,
    )
            .map(
              (item) =>
                  item['conversation_id']
                      ?.toString(),
            )
            .whereType<String>()
            .where(
              (id) => id.isNotEmpty,
            )
            .toList();

    if (conversationIds.isEmpty) {
      return [];
    }

    final conversations =
        <Map<String, dynamic>>[];

    for (final conversationId
        in conversationIds) {
      final conversation =
          await supabase
              .from('conversations')
              .select(
                'id, last_message, last_message_at, created_at',
              )
              .eq(
                'id',
                conversationId,
              )
              .maybeSingle();

      if (conversation != null) {
        conversations.add(
          Map<String, dynamic>.from(
            conversation,
          ),
        );
      }
    }

    return conversations;
  }
}