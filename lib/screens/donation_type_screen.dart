import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foundation.dart';
import '../services/app_settings.dart';
import 'donation_goods_screen.dart';
import 'donation_money_screen.dart';

// ================================================================
// DONATION TYPE SCREEN
// ================================================================

class DonationTypeScreen extends StatelessWidget {
  final Foundation foundation;

  const DonationTypeScreen({
    super.key,
    required this.foundation,
  });

  // ================================================================
  // LANGUAGE HELPER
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
  // THEME COLORS
  // ================================================================

  bool _isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  Color _background(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF101114)
        : const Color(0xFFF7F8FC);
  }

  Color _surface(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF1A1B20)
        : Colors.white;
  }

  Color _text(BuildContext context) {
    return _isDark(context)
        ? Colors.white
        : const Color(0xFF1C2230);
  }

  Color _muted(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF9DA3B0)
        : const Color(0xFF7B8495);
  }

  Color _border(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF30323A)
        : const Color(0xFFE3E6ED);
  }

  Color _blueLight(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF202D50)
        : const Color(0xFFE4ECFF);
  }

  Color _peach(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF3A2823)
        : const Color(0xFFFFE3D6);
  }

  Color _yellow(BuildContext context) {
    return _isDark(context)
        ? const Color(0xFF40391F)
        : const Color(0xFFFFF0B8);
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    final background = _background(context);
    final surface = _surface(context);
    final textDark = _text(context);
    final textMuted = _muted(context);
    final border = _border(context);
    final blueLight = _blueLight(context);
    final peach = _peach(context);
    final yellow = _yellow(context);

    final isDark = _isDark(context);

    final city =
        foundation.city?.trim().isNotEmpty == true
            ? foundation.city!.trim()
            : _textValue(
                settings,
                'location_unavailable',
                'Lokasi tidak tersedia',
                'Location not available',
              );

    return Scaffold(
      backgroundColor: background,

      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),

        slivers: [
          // ==========================================================
          // APP BAR
          // ==========================================================

          SliverAppBar(
            pinned: true,
            backgroundColor: background,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,

            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: textDark,
                ),
              ),
            ),

            centerTitle: true,

            title: Text(
              _textValue(
                settings,
                'donation',
                'Donasi',
                'Donation',
              ),
              style: TextStyle(
                color: textDark,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
          ),

          // ==========================================================
          // CONTENT
          // ==========================================================

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              25,
              14,
              25,
              40,
            ),

            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  // ==================================================
                  // HERO
                  // ==================================================

                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      // BADGE
                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: yellow,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          _textValue(
                            settings,
                            'make_difference',
                            'BUAT PERUBAHAN ✦',
                            'MAKE A DIFFERENCE ✦',
                          ),
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFFFD968)
                                : const Color(0xFF936B00),
                            fontSize: 9.5,
                            fontWeight:
                                FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),

                      const SizedBox(height: 13),

                      // HERO TITLE
                      Text(
                        _textValue(
                          settings,
                          'donation_hero_title',
                          'Kebaikanmu,\nberarti bagi mereka.',
                          'Your kindness,\nmakes a difference for them.',
                        ),
                        style: TextStyle(
                          color: textDark,
                          fontSize: 30,
                          height: 1.05,
                          fontWeight:
                              FontWeight.w800,
                          letterSpacing: -1.1,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        _textValue(
                          settings,
                          'donation_hero_subtitle',
                          'Pilih bentuk bantuan yang ingin kamu berikan.',
                          'Choose the type of support you would like to give.',
                        ),
                        style: TextStyle(
                          color: textMuted,
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  // ==================================================
                  // FOUNDATION
                  // ==================================================

                  Container(
                    padding:
                        const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color: border,
                      ),
                    ),

                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration:
                              BoxDecoration(
                            color: blueLight,
                            borderRadius:
                                BorderRadius.circular(
                              17,
                            ),
                          ),
                          child: const Icon(
                            Icons
                                .volunteer_activism_outlined,
                            color:
                                Color(0xFF2F52B5),
                            size: 29,
                          ),
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                _textValue(
                                  settings,
                                  'donating_to',
                                  'Kamu berdonasi kepada',
                                  'You are donating to',
                                ),
                                style: TextStyle(
                                  color: textMuted,
                                  fontSize: 10.5,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      foundation.name,
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                      style: TextStyle(
                                        color:
                                            textDark,
                                        fontSize: 15,
                                        fontWeight:
                                            FontWeight
                                                .w700,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 5),

                                  const Icon(
                                    Icons
                                        .verified_rounded,
                                    color:
                                        Color(
                                      0xFF2F52B5,
                                    ),
                                    size: 17,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 4),

                              Row(
                                children: [
                                  Icon(
                                    Icons
                                        .location_on_outlined,
                                    size: 13,
                                    color:
                                        textMuted,
                                  ),

                                  const SizedBox(
                                    width: 3,
                                  ),

                                  Expanded(
                                    child: Text(
                                      city,
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                      style:
                                          TextStyle(
                                        color:
                                            textMuted,
                                        fontSize:
                                            11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ==================================================
                  // SECTION TITLE
                  // ==================================================

                  Text(
                    _textValue(
                      settings,
                      'how_help',
                      'Bagaimana kamu ingin membantu?',
                      'How would you like to help?',
                    ),
                    style: TextStyle(
                      color: textDark,
                      fontSize: 18,
                      fontWeight:
                          FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    _textValue(
                      settings,
                      'choose_help_type',
                      'Pilih bentuk bantuan yang paling sesuai.',
                      'Choose the type of support that suits you best.',
                    ),
                    style: TextStyle(
                      color: textMuted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),

                  const SizedBox(height: 17),

                  // ==================================================
                  // DONASI UANG
                  // ==================================================

                  _DonationOptionCard(
                    backgroundColor:
                        blueLight,
                    iconBackground:
                        surface,
                    icon: Icons
                        .account_balance_wallet_rounded,
                    iconColor:
                        const Color(0xFF2F52B5),

                    title: _textValue(
                      settings,
                      'money_donation',
                      'Donasi Uang',
                      'Money Donation',
                    ),

                    tag: _textValue(
                      settings,
                      'payment_gateway',
                      'PAYMENT GATEWAY',
                      'PAYMENT GATEWAY',
                    ),

                    tagColor: isDark
                        ? const Color(0xFF293B69)
                        : const Color(0xFFDCE5FF),

                    description: _textValue(
                      settings,
                      'money_donation_description',
                      'Kirim bantuan secara langsung melalui payment gateway yang tersedia.',
                      'Send your support directly through the available payment gateway.',
                    ),

                    accentColor:
                        const Color(0xFF2F52B5),

                    textColor: textDark,
                    mutedColor: textMuted,

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DonationMoneyScreen(
                            foundation:
                                foundation,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 13),

                  // ==================================================
                  // DONASI BARANG
                  // ==================================================

                  _DonationOptionCard(
                    backgroundColor:
                        peach,
                    iconBackground:
                        surface,
                    icon: Icons
                        .inventory_2_rounded,
                    iconColor:
                        const Color(0xFFE47B55),

                    title: _textValue(
                      settings,
                      'goods_donation',
                      'Donasi Barang',
                      'Goods Donation',
                    ),

                    tag: _textValue(
                      settings,
                      'usable_goods',
                      'BARANG LAYAK',
                      'USABLE GOODS',
                    ),

                    tagColor: isDark
                        ? const Color(0xFF53362C)
                        : const Color(0xFFFFE9DE),

                    description: _textValue(
                      settings,
                      'goods_donation_description',
                      'Donasikan barang yang masih layak digunakan oleh yayasan.',
                      'Donate items that are still suitable for the foundation to use.',
                    ),

                    accentColor:
                        const Color(0xFFE47B55),

                    textColor: textDark,
                    mutedColor: textMuted,

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DonationGoodsScreen(
                            foundation:
                                foundation,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  // ==================================================
                  // VERIFIED INFORMATION
                  // ==================================================

                  Container(
                    padding:
                        const EdgeInsets.all(17),

                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF202D50)
                          : const Color(0xFFEAF0FF),

                      borderRadius:
                          BorderRadius.circular(21),

                      border: Border.all(
                        color: isDark
                            ? const Color(
                                0xFF334570,
                              )
                            : const Color(
                                0xFFDCE5FF,
                              ),
                      ),
                    ),

                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration:
                              BoxDecoration(
                            color: surface,
                            borderRadius:
                                BorderRadius.circular(
                              13,
                            ),
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color:
                                Color(0xFF2F52B5),
                            size: 22,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                _textValue(
                                  settings,
                                  'verified_foundation',
                                  'Yayasan terverifikasi',
                                  'Verified foundation',
                                ),
                                style: TextStyle(
                                  color:
                                      textDark,
                                  fontSize: 13.5,
                                  fontWeight:
                                      FontWeight
                                          .w700,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                _textValue(
                                  settings,
                                  'verified_foundation_description',
                                  'Yayasan ini telah melalui proses verifikasi Loopify. Donasi uang diproses melalui payment gateway.',
                                  'This foundation has been verified by Loopify. Money donations are processed through a payment gateway.',
                                ),
                                style: TextStyle(
                                  color:
                                      textMuted,
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
}

// ================================================================
// DONATION OPTION CARD
// ================================================================

class _DonationOptionCard
    extends StatelessWidget {
  final Color backgroundColor;
  final Color iconBackground;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String tag;
  final Color tagColor;
  final String description;
  final Color accentColor;
  final Color textColor;
  final Color mutedColor;
  final VoidCallback onTap;

  const _DonationOptionCard({
    required this.backgroundColor,
    required this.iconBackground,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.tag,
    required this.tagColor,
    required this.description,
    required this.accentColor,
    required this.textColor,
    required this.mutedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(22),

        child: Container(
          padding:
              const EdgeInsets.all(15),

          decoration: BoxDecoration(
            color: backgroundColor,

            borderRadius:
                BorderRadius.circular(22),

            border: Border.all(
              color:
                  accentColor.withOpacity(
                isDark ? 0.35 : 0.15,
              ),
            ),
          ),

          child: Row(
            children: [
              // ======================================================
              // ICON
              // ======================================================

              Container(
                width: 57,
                height: 57,

                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius:
                      BorderRadius.circular(17),
                ),

                child: Icon(
                  icon,
                  color: iconColor,
                  size: 27,
                ),
              ),

              const SizedBox(width: 13),

              // ======================================================
              // CONTENT
              // ======================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              color:
                                  textColor,
                              fontSize: 15.5,
                              fontWeight:
                                  FontWeight.w700,
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 7,
                        ),

                        Flexible(
                          child: Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 7,
                              vertical: 4,
                            ),

                            decoration:
                                BoxDecoration(
                              color:
                                  tagColor,
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                6,
                              ),
                            ),

                            child: Text(
                              tag,
                              maxLines: 1,
                              overflow:
                                  TextOverflow
                                      .ellipsis,

                              style: TextStyle(
                                color:
                                    iconColor,
                                fontSize: 8,
                                fontWeight:
                                    FontWeight
                                        .w800,
                                letterSpacing:
                                    0.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      description,
                      style: TextStyle(
                        color:
                            mutedColor,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 7),

              // ======================================================
              // ARROW
              // ======================================================

              Container(
                width: 31,
                height: 31,

                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white
                          .withOpacity(0.10)
                      : Colors.white
                          .withOpacity(0.65),
                  shape: BoxShape.circle,
                ),

                child: Icon(
                  Icons
                      .arrow_forward_ios_rounded,
                  color:
                      iconColor.withOpacity(
                    0.7,
                  ),
                  size: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}