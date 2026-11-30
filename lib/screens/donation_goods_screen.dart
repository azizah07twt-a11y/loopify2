import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/foundation.dart';
import '../services/app_settings.dart';
import 'delivery_method_screen.dart';

// ================================================================
// DONATION GOODS SCREEN
// ================================================================

class DonationGoodsScreen extends StatefulWidget {
  final Foundation foundation;

  const DonationGoodsScreen({
    super.key,
    required this.foundation,
  });

  @override
  State<DonationGoodsScreen> createState() =>
      _DonationGoodsScreenState();
}

class _DonationGoodsScreenState
    extends State<DonationGoodsScreen> {
  // ==============================================================
  // CONTROLLERS
  // ==============================================================

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  final ImagePicker picker = ImagePicker();

  // ==============================================================
  // STATE
  // ==============================================================

  String selectedCategory = 'Buku';

  final List<XFile> selectedImages = [];

  // ==============================================================
  // COLORS
  // ==============================================================

  static const Color primary =
      Color(0xFF2F52B5);

  static const Color lightBackground =
      Color(0xFFF7F8FC);

  static const Color darkBackground =
      Color(0xFF101114);

  static const Color lightSurface =
      Colors.white;

  static const Color darkSurface =
      Color(0xFF1A1B20);

  static const Color lightText =
      Color(0xFF1C2230);

  static const Color darkText =
      Colors.white;

  static const Color lightMuted =
      Color(0xFF7B8495);

  static const Color darkMuted =
      Color(0xFF9DA3B0);

  static const Color lightBorder =
      Color(0xFFE1E4EB);

  static const Color darkBorder =
      Color(0xFF30323A);

  static const Color peach =
      Color(0xFFFFE3D6);

  static const Color peachDark =
      Color(0xFF3A2923);

  static const Color yellow =
      Color(0xFFFFF0B8);

  static const Color yellowDark =
      Color(0xFF3A321B);

  static const Color lavender =
      Color(0xFFE8E4FF);

  static const Color lavenderDark =
      Color(0xFF29263D);

  static const Color mint =
      Color(0xFFDDF3EA);

  static const Color mintDarkBackground =
      Color(0xFF20342D);

  static const Color blueLight =
      Color(0xFFE4ECFF);

  static const Color blueDark =
      Color(0xFF202D50);

  // ==============================================================
  // CATEGORIES
  // ==============================================================

  final List<Map<String, dynamic>> categories = [
    {
      'id': 'pakaian',
      'nameId': 'Pakaian',
      'nameEn': 'Clothing',
      'icon': Icons.checkroom_rounded,
      'color': peach,
      'darkColor': peachDark,
      'iconColor': Color(0xFFE47B55),
    },
    {
      'id': 'buku',
      'nameId': 'Buku',
      'nameEn': 'Books',
      'icon': Icons.menu_book_rounded,
      'color': blueLight,
      'darkColor': blueDark,
      'iconColor': primary,
    },
    {
      'id': 'mainan',
      'nameId': 'Mainan',
      'nameEn': 'Toys',
      'icon': Icons.toys_rounded,
      'color': yellow,
      'darkColor': yellowDark,
      'iconColor': Color(0xFFD79A00),
    },
    {
      'id': 'sekolah',
      'nameId': 'Sekolah',
      'nameEn': 'School',
      'icon': Icons.backpack_rounded,
      'color': mint,
      'darkColor': mintDarkBackground,
      'iconColor': Color(0xFF3C9A73),
    },
    {
      'id': 'lainnya',
      'nameId': 'Lainnya',
      'nameEn': 'Others',
      'icon': Icons.category_rounded,
      'color': lavender,
      'darkColor': lavenderDark,
      'iconColor': Color(0xFF7668C9),
    },
  ];

  // ==============================================================
  // THEME HELPERS
  // ==============================================================

  bool isDark(BuildContext context) {
    return Theme.of(context).brightness ==
        Brightness.dark;
  }

  Color backgroundColor(BuildContext context) {
    return isDark(context)
        ? darkBackground
        : lightBackground;
  }

  Color surfaceColor(BuildContext context) {
    return isDark(context)
        ? darkSurface
        : lightSurface;
  }

  Color textColor(BuildContext context) {
    return isDark(context)
        ? darkText
        : lightText;
  }

  Color mutedColor(BuildContext context) {
    return isDark(context)
        ? darkMuted
        : lightMuted;
  }

  Color borderColor(BuildContext context) {
    return isDark(context)
        ? darkBorder
        : lightBorder;
  }

  // ==============================================================
  // LANGUAGE HELPER
  // ==============================================================

  String textValue(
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

  // ==============================================================
  // INIT
  // ==============================================================

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  // ==============================================================
  // PICK IMAGES
  // ==============================================================

  Future<void> pickImages() async {
    if (selectedImages.length >= 5) {
      return;
    }

    try {
      final images =
          await picker.pickMultiImage(
        imageQuality: 82,
      );

      if (images.isEmpty) {
        return;
      }

      if (!mounted) return;

      setState(() {
        for (final image in images) {
          if (selectedImages.length >= 5) {
            break;
          }

          if (!selectedImages.any(
            (item) => item.path == image.path,
          )) {
            selectedImages.add(image);
          }
        }
      });
    } catch (e) {
      debugPrint(
        'Error memilih foto: $e',
      );
    }
  }

  // ==============================================================
  // REMOVE IMAGE
  // ==============================================================

  void removeImage(int index) {
    if (index < 0 ||
        index >= selectedImages.length) {
      return;
    }

    setState(() {
      selectedImages.removeAt(index);
    });
  }

  // ==============================================================
  // CONTINUE
  // ==============================================================

  void continueToDelivery(
    AppSettings settings,
  ) {
    if (nameController.text
        .trim()
        .isEmpty) {
      showMessage(
        textValue(
          settings,
          'goods_name_required',
          'Nama barang belum diisi.',
          'Please enter the item name.',
        ),
      );
      return;
    }

    if (descriptionController.text
        .trim()
        .isEmpty) {
      showMessage(
        textValue(
          settings,
          'goods_description_required',
          'Tambahkan deskripsi barang terlebih dahulu.',
          'Please add an item description first.',
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DeliveryMethodScreen(
          foundation: widget.foundation,
        ),
      ),
    );
  }

  // ==============================================================
  // SNACKBAR
  // ==============================================================

  void showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior:
              SnackBarBehavior.floating,
          margin:
              const EdgeInsets.fromLTRB(
            18,
            0,
            18,
            90,
          ),
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
        ),
      );
  }

  // ==============================================================
  // BUILD
  // ==============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    // Wajib watch supaya theme dan bahasa
    // langsung berubah saat setting berubah.
    final settings =
        context.watch<AppSettings>();

    return Scaffold(
      backgroundColor:
          backgroundColor(context),

      body: Stack(
        children: [
          CustomScrollView(
            physics:
                const BouncingScrollPhysics(),

            slivers: [
              // ====================================================
              // APP BAR
              // ====================================================

              SliverAppBar(
                pinned: true,
                backgroundColor:
                    backgroundColor(context),
                surfaceTintColor:
                    Colors.transparent,
                elevation: 0,
                scrolledUnderElevation: 0,

                leading: Padding(
                  padding:
                      const EdgeInsets.only(
                    left: 10,
                  ),
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                      );
                    },
                    icon: Icon(
                      Icons
                          .arrow_back_ios_new_rounded,
                      size: 20,
                      color:
                          textColor(context),
                    ),
                  ),
                ),

                centerTitle: true,

                title: Text(
                  textValue(
                    settings,
                    'donation_goods',
                    'Donasi barang',
                    'Item donation',
                  ),
                  style: TextStyle(
                    color:
                        textColor(context),
                    fontSize: 19,
                    fontWeight:
                        FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),

              // ====================================================
              // CONTENT
              // ====================================================

              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  25,
                  16,
                  25,
                  145,
                ),

                sliver: SliverList(
                  delegate:
                      SliverChildListDelegate(
                    [
                      // ==================================================
                      // HERO
                      // ==================================================

                      buildHero(
                        context,
                        settings,
                      ),

                      const SizedBox(
                        height: 25,
                      ),

                      // ==================================================
                      // FOUNDATION
                      // ==================================================

                      buildFoundationCard(
                        context,
                        settings,
                      ),

                      const SizedBox(
                        height: 31,
                      ),

                      // ==================================================
                      // SECTION 1
                      // ==================================================

                      SectionHeader(
                        number: '01',
                        title: textValue(
                          settings,
                          'choose_category',
                          'Pilih kategori',
                          'Choose a category',
                        ),
                        subtitle: textValue(
                          settings,
                          'choose_category_description',
                          'Barang seperti apa yang ingin kamu donasikan?',
                          'What kind of item would you like to donate?',
                        ),
                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      buildCategories(
                        context,
                        settings,
                      ),

                      const SizedBox(
                        height: 32,
                      ),

                      // ==================================================
                      // SECTION 2
                      // ==================================================

                      SectionHeader(
                        number: '02',
                        title: textValue(
                          settings,
                          'item_detail',
                          'Detail barang',
                          'Item details',
                        ),
                        subtitle: textValue(
                          settings,
                          'item_detail_description',
                          'Bantu penerima memahami barangmu.',
                          'Help the recipient understand your item.',
                        ),
                      ),

                      const SizedBox(
                        height: 17,
                      ),

                      ModernTextField(
                        controller:
                            nameController,
                        label: textValue(
                          settings,
                          'item_name',
                          'Nama barang',
                          'Item name',
                        ),
                        hint: textValue(
                          settings,
                          'item_name_hint',
                          'Contoh: Buku matematika kelas 11',
                          'Example: Grade 11 mathematics book',
                        ),
                        icon:
                            Icons.inventory_2_outlined,
                        accentColor:
                            primary,
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      ModernTextField(
                        controller:
                            descriptionController,
                        label: textValue(
                          settings,
                          'item_description',
                          'Deskripsi',
                          'Description',
                        ),
                        hint: textValue(
                          settings,
                          'item_description_hint',
                          'Ceritakan kondisi, jumlah, atau detail lainnya...',
                          'Describe the condition, quantity, or other details...',
                        ),
                        icon:
                            Icons.notes_rounded,
                        accentColor:
                            const Color(
                          0xFF7B68C9,
                        ),
                        multiline: true,
                      ),

                      const SizedBox(
                        height: 32,
                      ),

                      // ==================================================
                      // SECTION 3
                      // ==================================================

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child:
                                SectionHeader(
                              number: '03',
                              title: textValue(
                                settings,
                                'item_photos',
                                'Foto barang',
                                'Item photos',
                              ),
                              subtitle: textValue(
                                settings,
                                'item_photos_description',
                                'Foto yang jelas akan membantu.',
                                'Clear photos will help.',
                              ),
                            ),
                          ),

                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  isDark(context)
                                      ? lavenderDark
                                      : lavender,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                20,
                              ),
                            ),
                            child: Text(
                              '${selectedImages.length}/5',
                              style:
                                  const TextStyle(
                                color:
                                    Color(
                                  0xFF6557B0,
                                ),
                                fontSize: 11,
                                fontWeight:
                                    FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      PhotoUploader(
                        images:
                            selectedImages,
                        onAdd:
                            pickImages,
                        onRemove:
                            removeImage,
                      ),

                      const SizedBox(
                        height: 10,
                      ),

                      Row(
                        children: [
                          const Icon(
                            Icons
                                .lightbulb_outline_rounded,
                            size: 15,
                            color:
                                Color(
                              0xFFCA8D00,
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Expanded(
                            child: Text(
                              textValue(
                                settings,
                                'photo_tip',
                                'Tips: gunakan foto yang terang dan tunjukkan kondisi barang dari beberapa sisi.',
                                'Tip: use clear photos and show the item condition from several angles.',
                              ),
                              style:
                                  TextStyle(
                                color:
                                    mutedColor(
                                  context,
                                ),
                                fontSize:
                                    11.5,
                                height:
                                    1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ===========================================================
          // BOTTOM BUTTON
          // ===========================================================

          Positioned(
            left: 17,
            right: 17,
            bottom: 11,

            child: SafeArea(
              top: false,

              child: Container(
                height: 67,
                padding:
                    const EdgeInsets.all(
                  5,
                ),

                decoration:
                    BoxDecoration(
                  color:
                      surfaceColor(
                    context,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    22,
                  ),
                  border: Border.all(
                    color:
                        borderColor(
                      context,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black
                              .withOpacity(
                        isDark(context)
                            ? 0.30
                            : 0.10,
                      ),
                      blurRadius: 24,
                      offset:
                          const Offset(
                        0,
                        7,
                      ),
                    ),
                  ],
                ),

                child: ElevatedButton(
                  onPressed: () {
                    continueToDelivery(
                      settings,
                    );
                  },

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        primary,
                    foregroundColor:
                        Colors.white,
                    elevation: 0,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        17,
                      ),
                    ),
                  ),

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    children: [
                      const Icon(
                        Icons
                            .local_shipping_rounded,
                        size: 20,
                      ),

                      const SizedBox(
                        width: 9,
                      ),

                      Text(
                        textValue(
                          settings,
                          'continue_delivery',
                          'Lanjut ke pengiriman',
                          'Continue to delivery',
                        ),
                        style:
                            const TextStyle(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.w700,
                        ),
                      ),

                      const SizedBox(
                        width: 8,
                      ),

                      const Icon(
                        Icons
                            .arrow_forward_rounded,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // HERO
  // ==============================================================

  Widget buildHero(
    BuildContext context,
    AppSettings settings,
  ) {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 6,
          ),

          decoration:
              BoxDecoration(
            color:
                isDark(context)
                    ? yellowDark
                    : yellow,
            borderRadius:
                BorderRadius.circular(
              20,
            ),
          ),

          child: Text(
            textValue(
              settings,
              'goods_hero_badge',
              'BERBAGI ITU BERARTI ✦',
              'SHARING MATTERS ✦',
            ),
            style: const TextStyle(
              color: Color(0xFF936B00),
              fontSize: 9.5,
              fontWeight:
                  FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
        ),

        const SizedBox(
          height: 12,
        ),

        Text(
          textValue(
            settings,
            'goods_hero_title',
            'Barang baik,\ncerita baru.',
            'Good items,\nnew stories.',
          ),
          style: TextStyle(
            color:
                textColor(context),
            fontSize: 31,
            height: 1.04,
            fontWeight:
                FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),

        const SizedBox(
          height: 10,
        ),

        Text(
          textValue(
            settings,
            'goods_hero_description',
            'Yuk, ceritakan barang yang ingin kamu berikan.',
            'Tell us about the item you would like to give.',
          ),
          style: TextStyle(
            color:
                mutedColor(context),
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  // ==============================================================
  // FOUNDATION CARD
  // ==============================================================

  Widget buildFoundationCard(
    BuildContext context,
    AppSettings settings,
  ) {
    return Container(
      padding:
          const EdgeInsets.all(
        14,
      ),

      decoration:
          BoxDecoration(
        color:
            surfaceColor(context),
        borderRadius:
            BorderRadius.circular(
          19,
        ),
        border:
            Border.all(
          color:
              borderColor(context),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,

            decoration:
                BoxDecoration(
              color:
                  isDark(context)
                      ? mintDarkBackground
                      : mint,
              borderRadius:
                  BorderRadius.circular(
                15,
              ),
            ),

            child: const Icon(
              Icons
                  .volunteer_activism_rounded,
              color:
                  Color(0xFF3C9A73),
              size: 24,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  textValue(
                    settings,
                    'goods_given_to',
                    'Barang akan diberikan ke',
                    'Items will be given to',
                  ),
                  style:
                      TextStyle(
                    color:
                        mutedColor(
                      context,
                    ),
                    fontSize: 10.5,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.foundation.name,
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            TextStyle(
                          color:
                              textColor(
                            context,
                          ),
                          fontSize: 14.5,
                          fontWeight:
                              FontWeight
                                  .w700,
                        ),
                      ),
                    ),

                    const SizedBox(
                      width: 5,
                    ),

                    const Icon(
                      Icons
                          .verified_rounded,
                      color: primary,
                      size: 16,
                    ),
                  ],
                ),

                const SizedBox(
                  height: 3,
                ),

                Row(
                  children: [
                    Icon(
                      Icons
                          .location_on_outlined,
                      color:
                          mutedColor(
                        context,
                      ),
                      size: 13,
                    ),

                    const SizedBox(
                      width: 3,
                    ),

                    Expanded(
                      child: Text(
                        widget.foundation
                                    .city
                                    ?.trim()
                                    .isNotEmpty ==
                                true
                            ? widget.foundation
                                .city!
                            : textValue(
                                settings,
                                'location_unavailable',
                                'Lokasi tidak tersedia',
                                'Location not available',
                              ),
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            TextStyle(
                          color:
                              mutedColor(
                            context,
                          ),
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            width: 34,
            height: 34,

            decoration:
                BoxDecoration(
              color:
                  isDark(context)
                      ? const Color(
                          0xFF202127,
                        )
                      : lightBackground,
              borderRadius:
                  BorderRadius.circular(
                11,
              ),
            ),

            child: Icon(
              Icons
                  .chevron_right_rounded,
              color:
                  mutedColor(context),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // CATEGORIES
  // ==============================================================

  Widget buildCategories(
    BuildContext context,
    AppSettings settings,
  ) {
    return SizedBox(
      height: 103,

      child: ListView.separated(
        scrollDirection:
            Axis.horizontal,

        physics:
            const BouncingScrollPhysics(),

        itemCount:
            categories.length,

        separatorBuilder:
            (_, __) =>
                const SizedBox(
          width: 10,
        ),

        itemBuilder:
            (_, index) {
          final item =
              categories[index];

          final String id =
              item['id'] as String;

          final String name =
              settings.language == 'en'
                  ? item['nameEn']
                      as String
                  : item['nameId']
                      as String;

          final IconData icon =
              item['icon'] as IconData;

          final Color itemColor =
              item['color'] as Color;

          final Color itemDarkColor =
              item['darkColor']
                  as Color;

          final Color iconColor =
              item['iconColor'] as Color;

          final bool selected =
              categoryIdFromName(
                    selectedCategory,
                  ) ==
                  id;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory =
                    item['nameId']
                        as String;
              });
            },

            child:
                AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 180,
              ),

              width: 92,

              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 8,
                vertical: 11,
              ),

              decoration:
                  BoxDecoration(
                color: selected
                    ? isDark(context)
                        ? itemDarkColor
                        : itemColor
                    : surfaceColor(
                        context,
                      ),

                borderRadius:
                    BorderRadius.circular(
                  18,
                ),

                border:
                    Border.all(
                  color: selected
                      ? iconColor
                          .withOpacity(
                          0.35,
                        )
                      : borderColor(
                          context,
                        ),
                  width:
                      selected
                          ? 1.4
                          : 1,
                ),
              ),

              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,

                children: [
                  Container(
                    width: 39,
                    height: 39,

                    decoration:
                        BoxDecoration(
                      color: selected
                          ? Colors.white
                              .withOpacity(
                              0.85,
                            )
                          : isDark(context)
                              ? itemDarkColor
                              : itemColor,
                      shape:
                          BoxShape.circle,
                    ),

                    child: Icon(
                      icon,
                      size: 20,
                      color:
                          iconColor,
                    ),
                  ),

                  const SizedBox(
                    height: 7,
                  ),

                  Text(
                    name,
                    maxLines: 1,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    style:
                        TextStyle(
                      color: selected
                          ? iconColor
                          : isDark(context)
                              ? darkMuted
                              : const Color(
                                  0xFF687184,
                                ),
                      fontSize: 11.5,
                      fontWeight:
                          FontWeight
                              .w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ==============================================================
  // CATEGORY ID
  // ==============================================================

  String categoryIdFromName(
    String name,
  ) {
    switch (name) {
      case 'Pakaian':
        return 'pakaian';

      case 'Buku':
        return 'buku';

      case 'Mainan':
        return 'mainan';

      case 'Sekolah':
        return 'sekolah';

      case 'Lainnya':
        return 'lainnya';

      default:
        return 'buku';
    }
  }
}

// ================================================================
// SECTION HEADER
// ================================================================

class SectionHeader extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;

  const SectionHeader({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [
        Container(
          width: 31,
          height: 31,

          decoration:
              BoxDecoration(
            color: dark
                ? const Color(
                    0xFF202D50,
                  )
                : const Color(
                    0xFFE5ECFF,
                  ),

            borderRadius:
                BorderRadius.circular(
              10,
            ),
          ),

          alignment:
              Alignment.center,

          child: Text(
            number,
            style:
                const TextStyle(
              color: Color(
                0xFF2F52B5,
              ),
              fontSize: 11,
              fontWeight:
                  FontWeight.w800,
            ),
          ),
        ),

        const SizedBox(
          width: 11,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            children: [
              Text(
                title,
                style: TextStyle(
                  color: dark
                      ? Colors.white
                      : const Color(
                          0xFF1C2230,
                        ),
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w700,
                  letterSpacing:
                      -0.3,
                ),
              ),

              const SizedBox(
                height: 3,
              ),

              Text(
                subtitle,
                style: TextStyle(
                  color: dark
                      ? const Color(
                          0xFF9DA3B0,
                        )
                      : const Color(
                          0xFF858D9D,
                        ),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ================================================================
// MODERN TEXT FIELD
// ================================================================

class ModernTextField
    extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Color accentColor;
  final bool multiline;

  const ModernTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.accentColor,
    this.multiline = false,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      decoration:
          BoxDecoration(
        color:
            dark
                ? const Color(
                    0xFF1A1B20,
                  )
                : Colors.white,

        borderRadius:
            BorderRadius.circular(
          18,
        ),

        border:
            Border.all(
          color: dark
              ? const Color(
                  0xFF30323A,
                )
              : const Color(
                  0xFFE3E6ED,
                ),
        ),
      ),

      child: TextField(
        controller:
            controller,

        minLines:
            multiline ? 5 : 1,

        maxLines:
            multiline ? 7 : 1,

        style:
            TextStyle(
          color: dark
              ? Colors.white
              : const Color(
                  0xFF1C2230,
                ),
          fontSize: 13.5,
          height: 1.45,
        ),

        decoration:
            InputDecoration(
          border:
              InputBorder.none,

          labelText:
              label,

          labelStyle:
              TextStyle(
            color: dark
                ? const Color(
                    0xFF9DA3B0,
                  )
                : const Color(
                    0xFF697285,
                  ),
            fontSize: 12,
            fontWeight:
                FontWeight.w600,
          ),

          floatingLabelStyle:
              TextStyle(
            color:
                accentColor,
            fontSize: 12,
            fontWeight:
                FontWeight.w700,
          ),

          hintText:
              hint,

          hintStyle:
              TextStyle(
            color: dark
                ? const Color(
                    0xFF666B77,
                  )
                : const Color(
                    0xFFA4AAB6,
                  ),
            fontSize: 13,
            height: 1.4,
          ),

          prefixIcon:
              Padding(
            padding:
                EdgeInsets.only(
              left: 14,
              right: 10,
              top:
                  multiline
                      ? 13
                      : 0,
            ),

            child: Align(
              alignment: multiline
                  ? Alignment
                      .topCenter
                  : Alignment
                      .center,

              widthFactor: 1,
              heightFactor: 1,

              child: Icon(
                icon,
                color:
                    accentColor,
                size: 20,
              ),
            ),
          ),

          contentPadding:
              EdgeInsets.fromLTRB(
            4,
            multiline
                ? 16
                : 10,
            16,
            multiline
                ? 15
                : 10,
          ),
        ),
      ),
    );
  }
}

// ================================================================
// PHOTO UPLOADER
// ================================================================

class PhotoUploader
    extends StatelessWidget {
  final List<XFile> images;
  final VoidCallback onAdd;
  final Function(int) onRemove;

  const PhotoUploader({
    super.key,
    required this.images,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final surface =
        dark
            ? const Color(0xFF1A1B20)
            : Colors.white;

    final border =
        dark
            ? const Color(0xFF30323A)
            : const Color(0xFFE1E4EB);

    final text =
        dark
            ? Colors.white
            : const Color(0xFF252B38);

    final muted =
        dark
            ? const Color(0xFF9DA3B0)
            : const Color(0xFF9299A7);

    if (images.isEmpty) {
      return GestureDetector(
        onTap: onAdd,

        child: Container(
          height: 155,
          width:
              double.infinity,

          decoration:
              BoxDecoration(
            color: surface,
            borderRadius:
                BorderRadius.circular(
              20,
            ),
            border:
                Border.all(
              color: border,
            ),
          ),

          child: Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,

              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration:
                      BoxDecoration(
                    color: dark
                        ? const Color(
                            0xFF202D50,
                          )
                        : const Color(
                            0xFFE6EDFF,
                          ),
                    shape:
                        BoxShape.circle,
                  ),

                  child:
                      const Icon(
                    Icons
                        .add_a_photo_rounded,
                    color:
                        Color(
                      0xFF2F52B5,
                    ),
                    size: 23,
                  ),
                ),

                const SizedBox(
                  height: 10,
                ),

                Text(
                  'Tambahkan foto',
                  style:
                      TextStyle(
                    color: text,
                    fontSize: 13.5,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  'Pilih dari galeri • maksimal 5',
                  style:
                      TextStyle(
                    color: muted,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 118,

      child: ListView.separated(
        scrollDirection:
            Axis.horizontal,

        physics:
            const BouncingScrollPhysics(),

        itemCount:
            images.length +
                (images.length < 5
                    ? 1
                    : 0),

        separatorBuilder:
            (_, __) =>
                const SizedBox(
          width: 10,
        ),

        itemBuilder:
            (_, index) {
          if (index ==
              images.length) {
            return GestureDetector(
              onTap: onAdd,

              child: Container(
                width: 118,

                decoration:
                    BoxDecoration(
                  color: surface,

                  borderRadius:
                      BorderRadius
                          .circular(
                    18,
                  ),

                  border:
                      Border.all(
                    color: border,
                  ),
                ),

                child:
                    const Icon(
                  Icons.add_rounded,
                  color: Color(
                    0xFF2F52B5,
                  ),
                  size: 30,
                ),
              ),
            );
          }

          return Stack(
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),

                child: Image.file(
                  File(
                    images[index].path,
                  ),
                  width: 118,
                  height: 118,
                  fit: BoxFit.cover,
                ),
              ),

              Positioned(
                top: 7,
                right: 7,

                child:
                    GestureDetector(
                  onTap: () =>
                      onRemove(
                    index,
                  ),

                  child:
                      Container(
                    width: 27,
                    height: 27,

                    decoration:
                        BoxDecoration(
                      color: Colors
                          .black
                          .withOpacity(
                        0.62,
                      ),
                      shape:
                          BoxShape.circle,
                    ),

                    child:
                        const Icon(
                      Icons
                          .close_rounded,
                      color:
                          Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}