import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/foundation.dart';
import '../services/app_settings.dart';
import 'chat_screen.dart';
import 'donation_type_screen.dart';

const Color primary = Color(0xFF2F52B5);

const Color lightBackground = Color(0xFFF7F8FC);
const Color lightSurface = Colors.white;
const Color lightText = Color(0xFF1C2230);
const Color lightMuted = Color(0xFF7B8495);
const Color lightBorder = Color(0xFFE4E7ED);

const Color darkBackground = Color(0xFF101114);
const Color darkSurface = Color(0xFF1A1B20);
const Color darkText = Colors.white;
const Color darkMuted = Color(0xFF9DA3B0);
const Color darkBorder = Color(0xFF30323A);

const Color blueLight = Color(0xFFE6EDFF);
const Color blueDark = Color(0xFF202D50);

const Color mint = Color(0xFFDDF3EA);
const Color mintDark = Color(0xFF31966D);

const Color peach = Color(0xFFFFE3D6);
const Color lavender = Color(0xFFE9E5FF);

// ================================================================
// FOUNDATION DETAIL
// ================================================================

class FoundationDetailScreen extends StatefulWidget {
  final Foundation foundation;

  const FoundationDetailScreen({
    super.key,
    required this.foundation,
  });

  @override
  State<FoundationDetailScreen> createState() =>
      _FoundationDetailScreenState();
}

class _FoundationDetailScreenState
    extends State<FoundationDetailScreen> {
  int selectedTab = 0;
  int selectedStory = 0;

  Foundation get foundation => widget.foundation;

  // ==============================================================
  // THEME
  // ==============================================================

  bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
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

  Color softBlueColor(BuildContext context) {
    return isDark(context)
        ? blueDark
        : blueLight;
  }

  Color tabBackgroundColor(BuildContext context) {
    return isDark(context)
        ? const Color(0xFF202229)
        : const Color(0xFFECEFF5);
  }

  Color infoBackgroundColor(BuildContext context) {
    return isDark(context)
        ? const Color(0xFF202D50)
        : const Color(0xFFEAF0FF);
  }

  // ==============================================================
  // LANGUAGE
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
  // SAFE DATA
  // ==============================================================

  String get cityText {
    final value = foundation.city?.trim();

    if (value == null || value.isEmpty) {
      return '-';
    }

    return value;
  }

  String get descriptionText {
    final value = foundation.description?.trim();

    if (value == null || value.isEmpty) {
      return '';
    }

    return value;
  }

  String get addressText {
    final value = foundation.address?.trim();

    if (value == null || value.isEmpty) {
      return '';
    }

    return value;
  }

  String get phoneText {
    final value = foundation.phone?.trim();

    if (value == null || value.isEmpty) {
      return '';
    }

    return value;
  }

  String get emailText {
    final value = foundation.email?.trim();

    if (value == null || value.isEmpty) {
      return '';
    }

    return value;
  }

  String get websiteText {
    final value = foundation.website?.trim();

    if (value == null || value.isEmpty) {
      return '';
    }

    return value;
  }

  String get establishedText {
    final value = foundation.establishedYear;

    if (value == null) {
      return '-';
    }

    return value.toString();
  }

  String get needsText {
    final dynamic value = foundation.needs;

    if (value == null) {
      return '';
    }

    if (value is String) {
      return value.trim();
    }

    if (value is List) {
      return value.join(', ');
    }

    return value.toString().trim();
  }

  // ==============================================================
  // IMAGES
  // ==============================================================

  List<String> get storyImages {
    final images = <String>[];

    final cover = foundation.coverUrl?.trim();
    final logo = foundation.logoUrl?.trim();

    if (cover != null && cover.isNotEmpty) {
      images.add(cover);
    }

    if (logo != null &&
        logo.isNotEmpty &&
        !images.contains(logo)) {
      images.add(logo);
    }

    return images;
  }

  void nextStory() {
    if (storyImages.length <= 1) {
      return;
    }

    setState(() {
      selectedStory =
          (selectedStory + 1) % storyImages.length;
    });
  }

  // ==============================================================
  // BUILD
  // ==============================================================

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return Scaffold(
      backgroundColor: backgroundColor(context),
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: buildHero(
                  context,
                  settings,
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  19,
                  0,
                  19,
                  120,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      buildStats(
                        context,
                        settings,
                      ),

                      const SizedBox(height: 22),

                      buildTabs(
                        context,
                        settings,
                      ),

                      const SizedBox(height: 22),

                      AnimatedSwitcher(
                        duration:
                            const Duration(milliseconds: 250),
                        child: selectedTab == 0
                            ? buildDetailTab(
                                context,
                                settings,
                              )
                            : buildDocumentationTab(
                                context,
                                settings,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          buildBottomBar(
            context,
            settings,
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
    final images = storyImages;

    return SizedBox(
      height: 305,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 258,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF294BA7),
                  Color(0xFF355CC2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          Positioned(
            right: -50,
            top: -40,
            child: Container(
              width: 155,
              height: 155,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.055),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // BACK BUTTON
          Positioned(
            top:
                MediaQuery.of(context).padding.top + 8,
            left: 18,
            child: HeaderButton(
              label: '‹',
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ),

          // SHARE BUTTON
          Positioned(
            top:
                MediaQuery.of(context).padding.top + 8,
            right: 18,
            child: HeaderButton(
              label: 'Bagikan',
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        textValue(
                          settings,
                          'foundation_share_ready',
                          'Profil yayasan siap dibagikan.',
                          'Foundation profile is ready to share.',
                        ),
                      ),
                      behavior:
                          SnackBarBehavior.floating,
                    ),
                  );
              },
            ),
          ),

          // FOUNDATION IMAGE + NAME
          Positioned(
            top: 70,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: nextStory,
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: blueLight,
                        shape: BoxShape.circle,
                      ),
                      clipBehavior:
                          Clip.antiAlias,
                      child: StoryImage(
                        imageUrl: images.isNotEmpty
                            ? images[selectedStory]
                            : null,
                      ),
                    ),
                  ),

                  const SizedBox(height: 13),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          foundation.name,
                          maxLines: 1,
                          overflow:
                              TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight:
                                FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                      ),

                    ],
                  ),

                  const SizedBox(height: 5),

                  Text(
                    cityText,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 0.3,
                    ),
                  ),

                  if (images.length > 1) ...[
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: List.generate(
                        images.length,
                        (index) {
                          final selected =
                              index == selectedStory;

                          return AnimatedContainer(
                            duration:
                                const Duration(
                              milliseconds: 200,
                            ),
                            margin:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 3,
                            ),
                            width:
                                selected ? 20 : 6,
                            height: 5,
                            decoration:
                                BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : Colors.white
                                      .withOpacity(
                                      0.4,
                                    ),
                              borderRadius:
                                  BorderRadius.circular(
                                10,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // STATS
  // ==============================================================

  Widget buildStats(
    BuildContext context,
    AppSettings settings,
  ) {
    final needs = needsText.isNotEmpty
        ? needsText
        : textValue(
            settings,
            'not_available',
            'Belum tersedia',
            'Not available',
          );

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: surfaceColor(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: borderColor(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark(context) ? 0.12 : 0.025),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: StatItem(
              title: textValue(
                settings,
                'location',
                'Lokasi',
                'Location',
              ),
              value: cityText,
            ),
          ),

          const VerticalDividerItem(),

          Expanded(
            child: StatItem(
              title: textValue(
                settings,
                'established',
                'Berdiri',
                'Established',
              ),
              value: establishedText,
            ),
          ),

          const VerticalDividerItem(),

          Expanded(
            child: StatItem(
              title: textValue(
                settings,
                'needs',
                'Kebutuhan',
                'Needs',
              ),
              value: needs,
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // TABS
  // ==============================================================

  Widget buildTabs(
    BuildContext context,
    AppSettings settings,
  ) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tabBackgroundColor(context),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: TabButton(
              title: textValue(
                settings,
                'foundation_details',
                'Detail yayasan',
                'Foundation details',
              ),
              selected: selectedTab == 0,
              onTap: () {
                setState(() {
                  selectedTab = 0;
                });
              },
            ),
          ),

          Expanded(
            child: TabButton(
              title: textValue(
                settings,
                'activity_documentation',
                'Dokumentasi kegiatan',
                'Activity documentation',
              ),
              selected: selectedTab == 1,
              onTap: () {
                setState(() {
                  selectedTab = 1;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // DETAIL TAB
  // ==============================================================

  Widget buildDetailTab(
    BuildContext context,
    AppSettings settings,
  ) {
    final description =
        descriptionText.isNotEmpty
            ? descriptionText
            : textValue(
                settings,
                'foundation_no_description',
                'Yayasan ini belum menambahkan deskripsi.',
                'This foundation has not added a description.',
              );

    final address =
        addressText.isNotEmpty
            ? addressText
            : textValue(
                settings,
                'address_not_available',
                'Alamat belum tersedia',
                'Address not available',
              );

    final phone =
        phoneText.isNotEmpty
            ? phoneText
            : textValue(
                settings,
                'not_available',
                'Belum tersedia',
                'Not available',
              );

    final email =
        emailText.isNotEmpty
            ? emailText
            : textValue(
                settings,
                'not_available',
                'Belum tersedia',
                'Not available',
              );

    final website =
        websiteText.isNotEmpty
            ? websiteText
            : textValue(
                settings,
                'not_available',
                'Belum tersedia',
                'Not available',
              );

    return Column(
      key: const ValueKey('detail'),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: textValue(
            settings,
            'about_foundation',
            'Tentang yayasan',
            'About the foundation',
          ),
          accent: primary,
        ),

        const SizedBox(height: 10),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: surfaceColor(context),
            borderRadius:
                BorderRadius.circular(22),
            border: Border.all(
              color: borderColor(context),
            ),
          ),
          child: Text(
            description,
            style: TextStyle(
              color: mutedColor(context),
              fontSize: 12.5,
              height: 1.65,
            ),
          ),
        ),

        const SizedBox(height: 27),

        SectionTitle(
          title: textValue(
            settings,
            'information',
            'Informasi',
            'Information',
          ),
          accent:
              const Color(0xFFE27B55),
        ),

        const SizedBox(height: 11),

        Container(
          decoration: BoxDecoration(
            color: surfaceColor(context),
            borderRadius:
                BorderRadius.circular(22),
            border: Border.all(
              color: borderColor(context),
            ),
          ),
          child: Column(
            children: [
              InfoTile(
                title: textValue(
                  settings,
                  'address',
                  'Alamat',
                  'Address',
                ),
                value: address,
              ),

              InfoDivider(
                color: borderColor(context),
              ),

              InfoTile(
                title: textValue(
                  settings,
                  'phone',
                  'Telepon',
                  'Phone',
                ),
                value: phone,
              ),

              InfoDivider(
                color: borderColor(context),
              ),

              InfoTile(
                title: 'Email',
                value: email,
              ),

              InfoDivider(
                color: borderColor(context),
              ),

              InfoTile(
                title: 'Website',
                value: website,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            color: infoBackgroundColor(context),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 3,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 13),
              Text(
                textValue(
                  settings,
                  'verified_foundation',
                  'Yayasan terverifikasi Loopify',
                  'Loopify verified foundation',
                ),
                style: TextStyle(
                  color: textColor(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                textValue(
                  settings,
                  'verified_foundation_description',
                  'Informasi yayasan telah melalui proses verifikasi sebelum dapat menerima donasi.',
                  'The foundation information has been verified before it can receive donations.',
                ),
                style: TextStyle(
                  color: mutedColor(context),
                  fontSize: 11.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==============================================================
  // DOCUMENTATION
  // ==============================================================

  Widget buildDocumentationTab(
    BuildContext context,
    AppSettings settings,
  ) {
    final images = storyImages;

    return Column(
      key: const ValueKey('documentation'),
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            Expanded(
              child: SectionTitle(
                title: textValue(
                  settings,
                  'activity_documentation',
                  'Dokumentasi kegiatan',
                  'Activity documentation',
                ),
                accent:
                    const Color(0xFF31946B),
              ),
            ),

            if (images.isNotEmpty)
              Text(
                settings.language == 'en'
                    ? '${images.length} photos'
                    : '${images.length} foto',
                style: TextStyle(
                  color:
                      mutedColor(context),
                  fontSize: 10.5,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
          ],
        ),

        const SizedBox(height: 6),

        Text(
          textValue(
            settings,
            'documentation_description',
            'Lihat kegiatan dan foto yang dibagikan yayasan.',
            'View activities and photos shared by the foundation.',
          ),
          style: TextStyle(
            color: mutedColor(context),
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 14),

        if (images.isEmpty)
          EmptyDocumentation(
            settings: settings,
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),
            itemCount: images.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.92,
            ),
            itemBuilder:
                (context, index) {
              return DocumentationPhoto(
                imageUrl: images[index],
                index: index,
              );
            },
          ),

        const SizedBox(height: 20),

        if (images.isNotEmpty)
          Container(
            padding:
                const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDark(context)
                  ? const Color(0xFF20352D)
                  : mint,
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    textValue(
                      settings,
                      'documentation_more',
                      'Dokumentasi akan terus bertambah seiring kegiatan yayasan.',
                      'Documentation will continue to grow as the foundation carries out more activities.',
                    ),
                    style: TextStyle(
                      color: isDark(context)
                          ? const Color(0xFF8DD1B2)
                          : const Color(0xFF317A5B),
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ==============================================================
  // BOTTOM BAR
  // ==============================================================

  Widget buildBottomBar(
    BuildContext context,
    AppSettings settings,
  ) {
    return Positioned(
      left: 14,
      right: 14,
      bottom: 10,
      child: SafeArea(
        top: false,
        child: Container(
          height: 66,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: surfaceColor(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor(context)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  isDark(context) ? 0.35 : 0.08,
                ),
                blurRadius: 25,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChatScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: const BorderSide(
                      color: primary,
                      width: 1.1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    textValue(settings, 'chat', 'Chat', 'Chat'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DonationTypeScreen(
                          foundation: foundation,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    textValue(
                      settings,
                      'donate_now',
                      'Donasi sekarang',
                      'Donate now',
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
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

// ================================================================
// STORY IMAGE
// ================================================================

class StoryImage extends StatelessWidget {
  final String? imageUrl;

  const StoryImage({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return const Center(
        child: Text(
          'Y',
          style: TextStyle(
            color: primary,
            fontSize: 36,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return const Center(
          child: Text(
            'Y',
            style: TextStyle(
              color: primary,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      },
    );
  }
}

// ================================================================
// DOCUMENTATION PHOTO
// ================================================================

class DocumentationPhoto
    extends StatelessWidget {
  final String imageUrl;
  final int index;

  const DocumentationPhoto({
    super.key,
    required this.imageUrl,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PhotoViewer(
              imageUrl: imageUrl,
            ),
          ),
        );
      },
      child: Hero(
        tag: 'foundation-photo-$index',
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(18),
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return Container(
                color: dark
                    ? blueDark
                    : blueLight,
                child: const Center(
                  child: Text(
                    'Foto',
                    style: TextStyle(
                      color: primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ================================================================
// PHOTO VIEWER
// ================================================================

class PhotoViewer extends StatelessWidget {
  final String imageUrl;

  const PhotoViewer({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            '‹',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 1,
            ),
          ),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

// ================================================================
// EMPTY DOCUMENTATION
// ================================================================

class EmptyDocumentation
    extends StatelessWidget {
  final AppSettings settings;

  const EmptyDocumentation({
    super.key,
    required this.settings,
  });

  String textValue(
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

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 25,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color:
            dark ? darkSurface : Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        border: Border.all(
          color:
              dark ? darkBorder : lightBorder,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 3,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(8),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            textValue(
              'no_documentation',
              'Belum ada dokumentasi',
              'No documentation yet',
            ),
            style: TextStyle(
              color:
                  dark ? darkText : lightText,
              fontSize: 14,
              fontWeight:
                  FontWeight.w700,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            textValue(
              'no_documentation_description',
              'Foto kegiatan yayasan akan muncul di sini setelah ditambahkan.',
              'Foundation activity photos will appear here once they are added.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              color:
                  dark ? darkMuted : lightMuted,
              fontSize: 11.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// HEADER BUTTON
// ================================================================

class HeaderButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const HeaderButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x33202F72),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 43,
            minHeight: 43,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: label == '‹' ? 30 : 11,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================
// STAT ITEM
// ================================================================

class StatItem extends StatelessWidget {
  final String title;
  final String value;

  const StatItem({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark ? darkMuted : const Color(0xFF8A92A3),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: dark ? darkText : const Color(0xFF252B38),
              fontSize: 12,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// VERTICAL DIVIDER
// ================================================================

class VerticalDividerItem
    extends StatelessWidget {
  const VerticalDividerItem({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      width: 1,
      height: 48,
      color: dark
          ? darkBorder
          : const Color(0xFFE7E9EE),
    );
  }
}

// ================================================================
// TAB BUTTON
// ================================================================

class TabButton extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const TabButton({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 220),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? dark
                  ? const Color(0xFF292B32)
                  : Colors.white
              : Colors.transparent,
          borderRadius:
              BorderRadius.circular(12),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color:
                        Colors.black.withOpacity(
                      dark ? 0.20 : 0.05,
                    ),
                    blurRadius: 7,
                    offset:
                        const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected
                ? primary
                : dark
                    ? darkMuted
                    : lightMuted,
            fontSize: 11.5,
            fontWeight: selected
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ================================================================
// SECTION TITLE
// ================================================================

class SectionTitle extends StatelessWidget {
  final String title;
  final Color accent;

  const SectionTitle({
    super.key,
    required this.title,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final dark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Row(
      children: [
        Container(
          width: 4,
          height: 21,
          decoration: BoxDecoration(
            color: accent,
            borderRadius:
                BorderRadius.circular(10),
          ),
        ),

        const SizedBox(width: 9),

        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color:
                  dark ? darkText : lightText,
              fontSize: 17,
              fontWeight:
                  FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ],
    );
  }
}

// ================================================================
// INFO TILE
// ================================================================

class InfoTile extends StatelessWidget {
  final String title;
  final String value;

  const InfoTile({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: dark ? darkMuted : const Color(0xFF8A92A3),
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: dark ? darkText : lightText,
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// INFO DIVIDER
// ================================================================

class InfoDivider extends StatelessWidget {
  final Color color;

  const InfoDivider({
    super.key,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 13,
      ),
      child: Divider(
        height: 1,
        thickness: 1,
        color: color,
      ),
    );
  }
}