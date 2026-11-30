import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/chat_services.dart';
import 'chat_room_screen.dart';

class SellerProfileScreen extends StatefulWidget {
  final Product product;

  const SellerProfileScreen({
    super.key,
    required this.product,
  });

  @override
  State<SellerProfileScreen> createState() =>
      _SellerProfileScreenState();
}

class _SellerProfileScreenState
    extends State<SellerProfileScreen> {
  // ================================================================
  // COLORS
  // ================================================================

  static const Color primary = Color(0xFF3158C2);
  static const Color primaryDark = Color(0xFF20243A);
  static const Color background = Color(0xFFF7F8FC);
  static const Color textMuted = Color(0xFF7B8495);
  static const Color border = Color(0xFFE2E6ED);

  // ================================================================
  // STATE
  // ================================================================

  bool isOpeningChat = false;
  int selectedTab = 0;

  // ================================================================
  // SELLER DATA
  // ================================================================

  String get sellerName {
    return widget.product.sellerName.isNotEmpty
        ? widget.product.sellerName
        : 'Penjual';
  }

  String get sellerAvatar {
    return widget.product.sellerAvatar;
  }

  double get sellerRating {
    return widget.product.sellerRating;
  }

  String get sellerLocation {
    return widget.product.location.isNotEmpty
        ? widget.product.location
        : 'Lokasi belum tersedia';
  }

  // ================================================================
  // CHAT
  // ================================================================

  Future<void> openChat() async {
    if (isOpeningChat) return;

    setState(() {
      isOpeningChat = true;
    });

    try {
      final chatService = ChatService();

      final conversationId =
          await chatService.getOrCreateConversation(
        widget.product.sellerId,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatRoomScreen(
            conversationId: conversationId,
            userName: sellerName,
            product: widget.product,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text(
              'Gagal membuka chat.',
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: primaryDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          isOpeningChat = false;
        });
      }
    }
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: primaryDark,
            size: 19,
          ),
        ),

        title: const Text(
          'Profil Penjual',
          style: TextStyle(
            color: primaryDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),

        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: primaryDark,
              size: 23,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            18,
            6,
            18,
            35,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildSellerHeader(),

              const SizedBox(height: 18),

              _buildTabs(),

              const SizedBox(height: 14),

              if (selectedTab == 0)
                _buildProducts()
              else
                _buildTestimonials(),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // SELLER HEADER
  // ================================================================

  Widget _buildSellerHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          // ----------------------------------------------------------
          // PROFILE TOP
          // ----------------------------------------------------------

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              _buildAvatar(),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            sellerName,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: primaryDark,
                              fontSize: 18,
                              fontWeight:
                                  FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),

                        const SizedBox(width: 5),

                        const Icon(
                          Icons.verified_rounded,
                          color: primary,
                          size: 18,
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: textMuted,
                          size: 15,
                        ),

                        const SizedBox(width: 4),

                        Expanded(
                          child: Text(
                            sellerLocation,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration:
                              const BoxDecoration(
                            color: Color(0xFF22B573),
                            shape: BoxShape.circle,
                          ),
                        ),

                        const SizedBox(width: 6),

                        const Text(
                          'Penjual aktif',
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 21),

          // ----------------------------------------------------------
          // STATS
          // ----------------------------------------------------------

          _buildStats(),

          const SizedBox(height: 19),

          // ----------------------------------------------------------
          // CHAT
          // ----------------------------------------------------------

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed:
                  isOpeningChat ? null : openChat,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryDark,
                disabledBackgroundColor:
                    primaryDark.withOpacity(0.6),
                foregroundColor: Colors.white,
                elevation: 0,
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),
              child: isOpeningChat
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons
                              .chat_bubble_outline_rounded,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Chat dengan penjual',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // AVATAR
  // ================================================================

  Widget _buildAvatar() {
    return Container(
      width: 74,
      height: 74,
      decoration: const BoxDecoration(
        color: Color(0xFFEAF0FF),
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: sellerAvatar.isNotEmpty
          ? Image.network(
              sellerAvatar,
              fit: BoxFit.cover,
              errorBuilder:
                  (context, error, stackTrace) {
                return const Icon(
                  Icons.person_rounded,
                  color: primary,
                  size: 36,
                );
              },
            )
          : const Icon(
              Icons.person_rounded,
              color: primary,
              size: 36,
            ),
    );
  }

  // ================================================================
  // STATS
  // ================================================================

  Widget _buildStats() {
    return Row(
      children: [
        Expanded(
          child: _statItem(
            value: sellerRating
                .toStringAsFixed(1),
            label: 'Rating',
            icon: Icons.star_rounded,
            iconColor:
                const Color(0xFFFFB000),
          ),
        ),

        _verticalDivider(),

        Expanded(
          child: _statItem(
            value: '0',
            label: 'Ulasan',
            icon:
                Icons.chat_bubble_outline_rounded,
            iconColor: primary,
          ),
        ),

        _verticalDivider(),

        Expanded(
          child: _statItem(
            value: '0',
            label: 'Produk',
            icon:
                Icons.inventory_2_outlined,
            iconColor: primary,
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      height: 42,
      color: border,
    );
  }

  Widget _statItem({
    required String value,
    required String label,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: iconColor,
          size: 20,
        ),

        const SizedBox(height: 5),

        Text(
          value,
          style: const TextStyle(
            color: primaryDark,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          label,
          style: const TextStyle(
            color: textMuted,
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }

  // ================================================================
  // TABS
  // ================================================================

  Widget _buildTabs() {
    return Container(
      width: double.infinity,
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _tabButton(
              title: 'Produk',
              count: '0',
              index: 0,
            ),
          ),

          const SizedBox(width: 5),

          Expanded(
            child: _tabButton(
              title: 'Testimoni',
              count: '0',
              index: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String title,
    required String count,
    required int index,
  }) {
    final active = selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFEAF0FF)
              : Colors.transparent,
          borderRadius:
              BorderRadius.circular(12),
        ),
        child: Center(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: title,
                  style: TextStyle(
                    color: active
                        ? primary
                        : textMuted,
                    fontSize: 11.5,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
                TextSpan(
                  text: '  ($count)',
                  style: TextStyle(
                    color: active
                        ? primary
                        : textMuted,
                    fontSize: 10,
                    fontWeight:
                        FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================================================================
  // PRODUCTS
  // ================================================================

  Widget _buildProducts() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 32,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF0FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: primary,
              size: 27,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'Belum ada produk',
            style: TextStyle(
              color: primaryDark,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Penjual ini belum memiliki produk\n'
            'yang tersedia untuk dibeli.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textMuted,
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // TESTIMONIALS
  // ================================================================

  Widget _buildTestimonials() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        18,
        34,
        18,
        34,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF0FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons
                  .chat_bubble_outline_rounded,
              color: primary,
              size: 27,
            ),
          ),

          const SizedBox(height: 17),

          const Text(
            'Belum ada testimoni',
            style: TextStyle(
              color: primaryDark,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Belum ada pembeli yang memberikan\n'
            'ulasan untuk penjual ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textMuted,
              fontSize: 10,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 18),

          GestureDetector(
            onTap: () {
              setState(() {});
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: const Text(
                'Coba lagi',
                style: TextStyle(
                  color: primary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}