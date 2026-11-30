import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/app_settings.dart';
import '../services/location_services.dart';
import '../services/chat_services.dart';
import '../models/product.dart';

import 'seller_profile_screen.dart';
import 'chat_room_screen.dart';
import 'transaction_detail_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  // ================================================================
  // COLORS
  // ================================================================

  static const Color primary = Color(0xFF20234F);
  static const Color productAccent = Color(0xFF3158C2);

  static const Color darkBackground = Color(0xFF101114);
  static const Color darkSurface = Color(0xFF1A1B20);

  static const Color lightBackground = Color(0xFFF7F8FC);
  static const Color lightSurface = Colors.white;

  static const Color darkMuted = Color(0xFF9DA3B0);
  static const Color lightMuted = Color(0xFF7D879A);

  static const Color darkBorder = Color(0xFF30323A);
  static const Color lightBorder = Color(0xFFE5E8EF);

  static const Color softBlueLight = Color(0xFFEAF0FF);
  static const Color softBlueDark = Color(0xFF202D50);

  // ================================================================
  // STATE
  // ================================================================

  Position? buyerPosition;
  double? distanceInKm;

  bool isLoadingLocation = false;
  bool isOpeningChat = false;

  // Loading khusus terjemahan deskripsi.
  bool isTranslatingDescription = false;

  // Hasil terjemahan hanya disimpan di state Flutter.
  // Deskripsi asli di database TIDAK diubah.
  String? translatedDescription;

  int selectedImageIndex = 0;

  // ================================================================
  // THEME HELPERS
  // ================================================================

  bool _isDark(BuildContext context) {
    return Theme.of(context).brightness ==
        Brightness.dark;
  }

  Color _background(BuildContext context) {
    return _isDark(context)
        ? darkBackground
        : lightBackground;
  }

  Color _surface(BuildContext context) {
    return _isDark(context)
        ? darkSurface
        : lightSurface;
  }

  Color _text(BuildContext context) {
    return _isDark(context)
        ? Colors.white
        : const Color(0xFF20243A);
  }

  Color _muted(BuildContext context) {
    return _isDark(context)
        ? darkMuted
        : lightMuted;
  }

  Color _border(BuildContext context) {
    return _isDark(context)
        ? darkBorder
        : lightBorder;
  }

  Color _softBlue(BuildContext context) {
    return _isDark(context)
        ? softBlueDark
        : softBlueLight;
  }

  // ================================================================
  // LANGUAGE
  // ================================================================

  String _textValue(
    AppSettings settings,
    String key,
    String indonesia,
    String english,
  ) {
    final result = settings.text(key);

    if (result == key) {
      return settings.language == 'en'
          ? english
          : indonesia;
    }

    return result;
  }

  // ================================================================
  // PRODUCT DESCRIPTION TRANSLATION
  // ================================================================

  Future<void> _translateDescriptionIfNeeded(
    AppSettings settings,
  ) async {
    final original =
        widget.product.description.trim();

    // Tidak ada deskripsi.
    if (original.isEmpty) {
      if (mounted) {
        setState(() {
          translatedDescription = null;
          isTranslatingDescription = false;
        });
      }
      return;
    }

    // Kalau bahasa Indonesia, tampilkan teks asli.
    if (settings.language != 'en') {
      if (mounted) {
        setState(() {
          translatedDescription = null;
          isTranslatingDescription = false;
        });
      }
      return;
    }

    // Kalau sudah pernah diterjemahkan,
    // jangan request lagi.
    if (translatedDescription != null &&
        translatedDescription!.isNotEmpty) {
      return;
    }

    if (mounted) {
      setState(() {
        isTranslatingDescription = true;
      });
    }

    try {
      final uri = Uri.parse(
        'https://api.mymemory.translated.net/get'
        '?q=${Uri.encodeQueryComponent(original)}'
        '&langpair=id|en',
      );

      final response = await http.get(uri);

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data =
            jsonDecode(response.body);

        final responseData =
            data['responseData'];

        final translated =
            responseData is Map
                ? responseData['translatedText']
                    ?.toString()
                    .trim()
                : null;

        if (translated != null &&
            translated.isNotEmpty) {
          setState(() {
            translatedDescription =
                translated;
            isTranslatingDescription = false;
          });

          return;
        }
      }

      // Kalau gagal, tetap tampilkan teks asli.
      setState(() {
        translatedDescription = null;
        isTranslatingDescription = false;
      });
    } catch (e) {
      debugPrint(
        'DESCRIPTION TRANSLATION ERROR: $e',
      );

      if (!mounted) return;

      // Jangan bikin halaman produk rusak
      // hanya karena layanan terjemahan gagal.
      setState(() {
        translatedDescription = null;
        isTranslatingDescription = false;
      });
    }
  }

  // ================================================================
  // PRODUCT IMAGES
  // ================================================================

  List<String> get productImages {
    if (widget.product.imageUrls.isNotEmpty) {
      return widget.product.imageUrls;
    }

    if (widget.product.imageUrl.isNotEmpty) {
      return [widget.product.imageUrl];
    }

    return [];
  }

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    loadDistance();

    // Terjemahan akan dijalankan setelah frame pertama.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        if (!mounted) return;

        final settings =
            context.read<AppSettings>();

        _translateDescriptionIfNeeded(
          settings,
        );
      },
    );
  }

  // ================================================================
  // DID CHANGE DEPENDENCIES
  // ================================================================

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Ketika AppSettings berubah, build akan jalan lagi.
    // Terjemahan dipanggil dari sini juga supaya ketika
    // user mengganti bahasa ke English, deskripsi ikut berubah.
    final settings =
        context.read<AppSettings>();

    if (settings.language == 'en' &&
        translatedDescription == null &&
        !isTranslatingDescription) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          if (!mounted) return;

          _translateDescriptionIfNeeded(
            settings,
          );
        },
      );
    }

    if (settings.language != 'en' &&
        translatedDescription != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          if (!mounted) return;

          setState(() {
            translatedDescription = null;
            isTranslatingDescription = false;
          });
        },
      );
    }
  }

  // ================================================================
  // LOCATION
  // ================================================================

  Future<void> loadDistance() async {
    if (!mounted) return;

    setState(() {
      isLoadingLocation = true;
    });

    try {
      final position =
          await LocationService.getCurrentPosition();

      if (!mounted) return;

      if (position != null &&
          widget.product.sellerLatitude != null &&
          widget.product.sellerLongitude != null) {
        final distance =
            LocationService.calculateDistance(
          buyerLatitude: position.latitude,
          buyerLongitude: position.longitude,
          sellerLatitude:
              widget.product.sellerLatitude!,
          sellerLongitude:
              widget.product.sellerLongitude!,
        );

        setState(() {
          buyerPosition = position;
          distanceInKm = distance;
          isLoadingLocation = false;
        });
      } else {
        setState(() {
          isLoadingLocation = false;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoadingLocation = false;
      });
    }
  }

  // ================================================================
  // FORMAT PRICE
  // ================================================================

  String formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(price);
  }

  // ================================================================
  // OPEN CHAT
  // ================================================================

  
Future<void> openChat() async {
  if (isOpeningChat) return;

  setState(() {
    isOpeningChat = true;
  });

  try {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final sellerId = widget.product.sellerId.trim();

    if (sellerId.isEmpty) {
      throw Exception('ID penjual tidak ditemukan.');
    }

    if (sellerId == user.id) {
      throw Exception('Kamu tidak bisa chat dengan akun sendiri.');
    }

    final chatService = ChatService();

    final conversationId =
        await chatService.getOrCreateConversation(sellerId);

    if (!mounted) return;

    if (conversationId.trim().isEmpty) {
      throw Exception('Conversation ID tidak ditemukan.');
    }

    final settings = context.read<AppSettings>();

    final sellerName = widget.product.sellerName.trim().isNotEmpty
        ? widget.product.sellerName
        : _textValue(
            settings,
            'seller',
            'Penjual',
            'Seller',
          );

    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          conversationId: conversationId,
          userName: sellerName,
          product: widget.product,
        ),
      ),
    );
  } catch (e, stackTrace) {
    debugPrint('OPEN CHAT ERROR: $e');
    debugPrint('$stackTrace');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal membuka chat: $e'),
        behavior: SnackBarBehavior.floating,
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
  // OPEN SELLER PROFILE
  // ================================================================

  void openSellerProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SellerProfileScreen(
          product: widget.product,
        ),
      ),
    );
  }

  // ================================================================
  // MAIN IMAGE
  // ================================================================

  Widget _buildMainImage(List<String> images) {
    final mutedColor = _muted(context);

    return Hero(
      tag: 'product-image-${widget.product.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          height: 330,
          color: _surface(context),
          child: images.isEmpty
              ? Center(
                  child: Icon(
                    Icons.image_outlined,
                    size: 48,
                    color: mutedColor,
                  ),
                )
              : Image.network(
                  images[selectedImageIndex],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 48,
                        color: mutedColor,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  // ================================================================
  // THUMBNAILS
  // ================================================================

  Widget _buildThumbnails(
    List<String> images,
  ) {
    if (images.length <= 1) {
      return const SizedBox.shrink();
    }

    final surface =
        _surface(context);

    final borderColor =
        _border(context);

    final mutedColor =
        _muted(context);

    return SizedBox(
      height: 62,

      child: ListView.separated(
        scrollDirection:
            Axis.horizontal,

        itemCount:
            images.length,

        separatorBuilder:
            (_, __) =>
                const SizedBox(
          width: 8,
        ),

        itemBuilder:
            (context, index) {
          final selected =
              selectedImageIndex ==
                  index;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedImageIndex =
                    index;
              });
            },

            child:
                AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 180,
              ),

              width: 62,
              height: 62,

              padding:
                  const EdgeInsets.all(2),

              decoration:
                  BoxDecoration(
                color: surface,
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
                border:
                    Border.all(
                  color: selected
                      ? primary
                      : borderColor,
                  width:
                      selected ? 2 : 1,
                ),
              ),

              clipBehavior:
                  Clip.antiAlias,

              child: ClipRRect(
                borderRadius:
                    BorderRadius.circular(
                  11,
                ),

                child: Image.network(
                  images[index],
                  fit:
                      BoxFit.cover,

                  errorBuilder:
                      (context, error,
                          stackTrace) {
                    return Icon(
                      Icons
                          .image_outlined,
                      color:
                          mutedColor,
                      size: 20,
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ================================================================
  // SELLER
  // ================================================================

  Widget _buildSellerCard(AppSettings settings) {
    final textColor = _text(context);
    final mutedColor = _muted(context);
    final softBlue = _softBlue(context);

    final sellerName = widget.product.sellerName.isNotEmpty
        ? widget.product.sellerName
        : _textValue(settings, 'seller', 'Penjual', 'Seller');

    return InkWell(
      onTap: openSellerProfile,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: softBlue,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: widget.product.sellerAvatar.isNotEmpty
                  ? Image.network(
                      widget.product.sellerAvatar,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person_rounded,
                          color: primary,
                          size: 24,
                        );
                      },
                    )
                  : const Icon(
                      Icons.person_rounded,
                      color: primary,
                      size: 24,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          sellerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.verified_rounded,
                        color: primary,
                        size: 14,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFB000),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.product.sellerRating.toStringAsFixed(1),
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _textValue(
                          settings,
                          'trusted_seller',
                          'Penjual',
                          'Seller',
                        ),
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _textValue(
                settings,
                'view_profile',
                'Lihat profil',
                'View profile',
              ),
              style: const TextStyle(
                color: primary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.chevron_right_rounded,
              color: primary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // DESCRIPTION
  // ================================================================

  Widget _buildDescription(AppSettings settings) {
    final originalDescription = widget.product.description.trim();
    final mutedColor = _muted(context);

    String displayedDescription;

    if (originalDescription.isEmpty) {
      displayedDescription = _textValue(
        settings,
        'no_description',
        'Penjual belum menambahkan deskripsi untuk barang ini.',
        'The seller has not added a description for this item.',
      );
    } else if (settings.language == 'en' &&
        translatedDescription != null &&
        translatedDescription!.isNotEmpty) {
      displayedDescription = translatedDescription!;
    } else {
      displayedDescription = originalDescription;
    }

    return _section(
      title: _textValue(
        settings,
        'about_item',
        'Tentang barang',
        'About this item',
      ),
      child: isTranslatingDescription && settings.language == 'en'
          ? Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Translating description...',
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            )
          : Text(
              displayedDescription,
              style: TextStyle(
                color: mutedColor,
                fontSize: 12,
                height: 1.6,
              ),
            ),
    );
  }

  // ================================================================
  // DELIVERY
  // ================================================================

  Widget _buildDeliveryCard(AppSettings settings) {
    final hasDistance = distanceInKm != null;
    final textColor = _text(context);
    final mutedColor = _muted(context);

    return _section(
      title: _textValue(
        settings,
        'delivery',
        'Pengiriman',
        'Delivery',
      ),
      child: isLoadingLocation
          ? Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _textValue(
                    settings,
                    'getting_location',
                    'Mengambil lokasi kamu...',
                    'Getting your location...',
                  ),
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
              ],
            )
          : hasDistance
              ? Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: primary,
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.language == 'en'
                                ? '${distanceInKm!.toStringAsFixed(1)} km from your location'
                                : '${distanceInKm!.toStringAsFixed(1)} km dari lokasi kamu',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            LocationService.estimateDelivery(distanceInKm!),
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      color: mutedColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _textValue(
                          settings,
                          'seller_location_unavailable',
                          'Lokasi penjual belum tersedia.',
                          'Seller location is not available.',
                        ),
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  // ================================================================
  // SECTION
  // ================================================================

  Widget _section({
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: _text(context),
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final settings =
        context.watch<AppSettings>();

    final images =
        productImages;

    final backgroundColor =
        _background(context);

    final surfaceColor =
        _surface(context);

    final textColor =
        _text(context);

    final mutedColor =
        _muted(context);

    final borderColor =
        _border(context);

    return Scaffold(
      backgroundColor:
          backgroundColor,

      // ============================================================
      // APP BAR
      // ============================================================

      appBar: AppBar(
        backgroundColor:
            backgroundColor,

        elevation: 0,

        scrolledUnderElevation:
            0,

        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },

          icon: Icon(
            Icons
                .arrow_back_ios_new_rounded,
            color: textColor,
            size: 19,
          ),
        ),

        title: Text(
          _textValue(
            settings,
            'product_detail',
            'Detail Produk',
            'Product Detail',
          ),
          style: TextStyle(
            color: textColor,
            fontSize: 17,
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),

      // ============================================================
      // BODY
      // ============================================================

      body: SafeArea(
        child:
            SingleChildScrollView(
          physics:
              const BouncingScrollPhysics(),

          padding:
              const EdgeInsets.fromLTRB(
            18,
            8,
            18,
            125,
          ),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              // IMAGE

              _buildMainImage(
                images,
              ),

              if (images.length > 1) ...[
                const SizedBox(
                  height: 10,
                ),

                _buildThumbnails(
                  images,
                ),
              ],

              const SizedBox(
                height: 24,
              ),

              // ====================================================
              // PRODUCT NAME
              // ====================================================

              Text(
                widget.product.name,
                maxLines: 2,
                overflow:
                    TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 24,
                  height: 1.15,
                  fontWeight:
                      FontWeight.w800,
                  letterSpacing:
                      -0.7,
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              // PRICE

              Text(
                formatPrice(
                  widget.product.price,
                ),
                style:
                    const TextStyle(
                  color: productAccent,
                  fontSize: 22,
                  fontWeight:
                      FontWeight.w800,
                  letterSpacing:
                      -0.4,
                ),
              ),

              const SizedBox(
                height: 7,
              ),

              // LOCATION

              Row(
                children: [
                  Icon(
                    Icons
                        .location_on_outlined,
                    color:
                        mutedColor,
                    size: 15,
                  ),

                  const SizedBox(
                    width: 4,
                  ),

                  Expanded(
                    child: Text(
                      widget.product
                              .location
                              .isNotEmpty
                          ? widget.product
                              .location
                          : _textValue(
                              settings,
                              'location_unavailable',
                              'Lokasi belum tersedia',
                              'Location not available',
                            ),
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style: TextStyle(
                        color:
                            mutedColor,
                        fontSize:
                            10.5,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 24,
              ),

              // ====================================================
              // SELLER
              // ====================================================

              _section(
                title: _textValue(
                  settings,
                  'seller',
                  'Penjual',
                  'Seller',
                ),
                child:
                    _buildSellerCard(
                  settings,
                ),
              ),

              const SizedBox(
                height: 22,
              ),

              // ====================================================
              // DESCRIPTION
              // ====================================================

              _buildDescription(
                settings,
              ),

              const SizedBox(
                height: 22,
              ),

              // ====================================================
              // DELIVERY
              // ====================================================

              _buildDeliveryCard(
                settings,
              ),
            ],
          ),
        ),
      ),

      // ============================================================
      // BOTTOM ACTION
      // ============================================================

      bottomNavigationBar:
          Container(
        padding:
            const EdgeInsets.fromLTRB(
          16,
          10,
          16,
          14,
        ),

        decoration:
            BoxDecoration(
          color:
              surfaceColor,

          border:
              Border(
            top: BorderSide(
              color:
                  borderColor,
            ),
          ),

          boxShadow: [
            BoxShadow(
              color:
                  Colors.black.withOpacity(
                _isDark(context)
                    ? 0.30
                    : 0.05,
              ),
              blurRadius: 20,
              offset:
                  const Offset(
                0,
                -6,
              ),
            ),
          ],
        ),

        child: SafeArea(
          top: false,

          child: Row(
            children: [
              // ====================================================
              // CHAT
              // ====================================================

              SizedBox(
                width: 55,
                height: 52,

                child:
                    OutlinedButton(
                  onPressed:
                      isOpeningChat
                          ? null
                          : openChat,

                  style:
                      OutlinedButton
                          .styleFrom(
                    foregroundColor:
                        const Color(0xFF20234F),

                    disabledForegroundColor:
                        const Color(0xFF20234F).withOpacity(
                      0.45,
                    ),

                    side:
                        const BorderSide(
                      color:
                          const Color(0xFF20234F),
                      width: 1.2,
                    ),

                    padding:
                        EdgeInsets.zero,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                    ),
                  ),

                  child:
                      isOpeningChat
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2,
                                color:
                                    primary,
                              ),
                            )
                          : const Icon(
                              Icons
                                  .chat_bubble_outline_rounded,
                              size: 21,
                            ),
                ),
              ),

              const SizedBox(
                width: 10,
              ),

              // ====================================================
              // BUY
              // ====================================================

              Expanded(
                child:
                    SizedBox(
                  height: 52,

                  child:
                      ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TransactionDetailScreen(
                            product:
                                widget.product,
                          ),
                        ),
                      );
                    },

                    style:
                        ElevatedButton
                            .styleFrom(
                      backgroundColor:
                          const Color(0xFF20234F),
                      foregroundColor:
                          Colors.white,
                      elevation: 0,

                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                          16,
                        ),
                      ),
                    ),

                    child:
                        Text(
                      _textValue(
                        settings,
                        'buy_now',
                        'Beli sekarang',
                        'Buy now',
                      ),
                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w800,
                        letterSpacing:
                            -0.1,
                      ),
                    ),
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