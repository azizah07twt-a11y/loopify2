import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/app_settings.dart';

import 'login_screen.dart';
import 'register_screen.dart';
import 'purchase_history_screen.dart';
import 'selling_screen.dart';
import 'my_products_screen.dart';

class ProfileScreen extends StatefulWidget {
  
  final VoidCallback? onThemeChanged;
  final ValueChanged<String>? onLanguageChanged;
  final bool? isDark;

  const ProfileScreen({
    super.key,
    this.onThemeChanged,
    this.onLanguageChanged,
    this.isDark,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ================================================================
  // COLORS
  // ================================================================

  static const Color primary = Color(0xFF3158C2);

  final SupabaseClient supabase =
      Supabase.instance.client;

  StreamSubscription<AuthState>? _authSubscription;

  User? currentUser;

  Map<String, dynamic>? profileData;

  int productCount = 0;

  bool loadingProfile = false;
  bool loadingProducts = false;
  bool loggingOut = false;

  // ================================================================
  // INIT
  // ================================================================

  @override
  void initState() {
    super.initState();

    _checkAuth();

    _authSubscription =
        supabase.auth.onAuthStateChange.listen(
      (AuthState state) {
        if (!mounted) return;

        final user = state.session?.user;

        setState(() {
          currentUser = user;
        });

        if (user != null) {
          _loadProfile(user.id);
          _loadProductCount(user.id);
        } else {
          setState(() {
            profileData = null;
            productCount = 0;
          });
        }
      },
    );
  }

  // ================================================================
  // AUTH CHECK
  // ================================================================

  void _checkAuth() {
    final user = supabase.auth.currentUser;

    if (!mounted) return;

    setState(() {
      currentUser = user;
    });

    if (user != null) {
      _loadProfile(user.id);
      _loadProductCount(user.id);
    }
  }

  // ================================================================
  // LOAD PROFILE
  // ================================================================

  Future<void> _loadProfile(
    String userId,
  ) async {
    if (!mounted) return;

    setState(() {
      loadingProfile = true;
    });

    try {
      final data = await supabase
          .from('profiles')
          .select(
            'id, full_name, avatar_url, location, rating',
          )
          .eq('id', userId)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        profileData = data;
        loadingProfile = false;
      });
    } catch (e) {
      debugPrint(
        'PROFILE ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        loadingProfile = false;
      });
    }
  }

  // ================================================================
  // LOAD PRODUCT COUNT
  // ================================================================

  Future<void> _loadProductCount(
    String userId,
  ) async {
    if (!mounted) return;

    setState(() {
      loadingProducts = true;
    });

    try {
      final response = await supabase
          .from('products')
          .select('id')
          .eq('seller_id', userId);

      if (!mounted) return;

      setState(() {
        productCount =
            (response as List).length;
        loadingProducts = false;
      });
    } catch (e) {
      debugPrint(
        'PRODUCT COUNT ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        productCount = 0;
        loadingProducts = false;
      });
    }
  }

  // ================================================================
  // DISPLAY NAME
  // ================================================================

  String get displayName {
    final name =
        profileData?['full_name']
            ?.toString()
            .trim();

    if (name != null && name.isNotEmpty) {
      return name;
    }

    final metadataName =
        currentUser
            ?.userMetadata?['full_name']
            ?.toString()
            .trim();

    if (metadataName != null &&
        metadataName.isNotEmpty) {
      return metadataName;
    }

    final email =
        currentUser?.email ?? '';

    if (email.isNotEmpty) {
      return email.split('@').first;
    }

    return 'Pengguna Loopify';
  }

  // ================================================================
  // EMAIL
  // ================================================================

  String get email {
    return currentUser?.email ?? '';
  }

  // ================================================================
  // LOCATION
  // ================================================================

  String get location {
    final value =
        profileData?['location']
            ?.toString()
            .trim();

    if (value != null &&
        value.isNotEmpty) {
      return value;
    }

    return 'Lokasi belum diatur';
  }

  // ================================================================
  // AVATAR
  // ================================================================

  String get avatarUrl {
    return profileData?['avatar_url']
            ?.toString() ??
        '';
  }

  // ================================================================
  // RATING
  // ================================================================

  double get rating {
    final value =
        profileData?['rating'];

    if (value == null) {
      return 0;
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0;
  }

  // ================================================================
  // OPEN EDIT PROFILE
  // ================================================================

  Future<void> _openEditProfile() async {
    if (currentUser == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          userId: currentUser!.id,
          initialName: displayName,
          initialLocation:
              location == 'Lokasi belum diatur'
                  ? ''
                  : location,
        ),
      ),
    );

    if (result == true &&
        currentUser != null) {
      await _loadProfile(
        currentUser!.id,
      );
    }
  }

  // ================================================================
  // OPEN SELLING
  // ================================================================

  void _openSelling() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyProductsScreen(),
      ),
    ).then((_) {
      if (currentUser != null) {
        _loadProductCount(
          currentUser!.id,
        );
      }
    });
  }

  // ================================================================
  // OPEN PURCHASE HISTORY
  // ================================================================

  void _openPurchaseHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const PurchaseHistoryScreen(),
      ),
    );
  }

  // ================================================================
  // LANGUAGE
  // ================================================================

  void _openLanguage() {
    final settings =
        context.read<AppSettings>();

    final languages = [
      {
        'code': 'id',
        'name': 'Indonesia',
      },
      {
        'code': 'en',
        'name': 'English',
      },
      {
        'code': 'ms',
        'name': 'Melayu (Malaysia)',
      },
      {
        'code': 'zh',
        'name': '中文',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor:
          Theme.of(context)
              .colorScheme
              .surface,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(
              20,
              14,
              20,
              20,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration:
                        BoxDecoration(
                      color: Theme.of(
                        context,
                      )
                          .colorScheme
                          .onSurface
                          .withValues(
                            alpha: 0.15,
                          ),
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                Text(
                  settings.text(
                    'choose_language',
                  ),
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight:
                        FontWeight.w800,
                    color: Theme.of(
                      context,
                    )
                        .colorScheme
                        .onSurface,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  _languageDescription(
                    settings.language,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(
                      context,
                    )
                        .colorScheme
                        .onSurface
                        .withValues(
                          alpha: 0.55,
                        ),
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                ...languages.map(
                  (item) {
                    final code =
                        item['code']!;

                    final name =
                        item['name']!;

                    final selected =
                        settings.language ==
                            code;

                    return ListTile(
                      contentPadding:
                          EdgeInsets.zero,

                      leading: Icon(
                        Icons
                            .language_rounded,
                        color: selected
                            ? Theme.of(
                                context,
                              )
                                .colorScheme
                                .primary
                            : Theme.of(
                                context,
                              )
                                .colorScheme
                                .onSurface
                                .withValues(
                                  alpha: 0.55,
                                ),
                      ),

                      title: Text(
                        name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight
                                  .w800
                              : FontWeight
                                  .w500,
                          color: Theme.of(
                            context,
                          )
                              .colorScheme
                              .onSurface,
                        ),
                      ),

                      trailing: Icon(
                        selected
                            ? Icons
                                .radio_button_checked_rounded
                            : Icons
                                .radio_button_off_rounded,
                        color: selected
                            ? Theme.of(
                                context,
                              )
                                .colorScheme
                                .primary
                            : Theme.of(
                                context,
                              )
                                .colorScheme
                                .onSurface
                                .withValues(
                                  alpha: 0.3,
                                ),
                      ),

                      onTap: () async {
                        await settings
                            .setLanguage(
                          code,
                        );

                        // Callback lama tetap
                        // dibiarkan kompatibel.
                        widget
                            .onLanguageChanged
                            ?.call(code);

                        if (sheetContext
                            .mounted) {
                          Navigator.pop(
                            sheetContext,
                          );
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================================================================
  // LANGUAGE DESCRIPTION
  // ================================================================

  String _languageDescription(
    String language,
  ) {
    switch (language) {
      case 'en':
        return 'Choose the language used throughout Loopify.';

      case 'ms':
        return 'Pilih bahasa yang digunakan dalam Loopify.';

      case 'zh':
        return '选择 Loopify 使用的语言。';

      default:
        return 'Pilih bahasa yang digunakan di seluruh Loopify.';
    }
  }

  // ================================================================
  // LANGUAGE NAME
  // ================================================================

  String _languageName(
    String code,
  ) {
    switch (code) {
      case 'en':
        return 'English';

      case 'ms':
        return 'Melayu (Malaysia)';

      case 'zh':
        return '中文';

      default:
        return 'Indonesia';
    }
  }

  // ================================================================
  // THEME
  // ================================================================

  void _openTheme() {
    final settings =
        context.read<AppSettings>();

    showModalBottomSheet(
      context: context,
      backgroundColor:
          Theme.of(context)
              .colorScheme
              .surface,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.fromLTRB(
              20,
              14,
              20,
              20,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration:
                        BoxDecoration(
                      color: Theme.of(
                        context,
                      )
                          .colorScheme
                          .onSurface
                          .withValues(
                            alpha: 0.15,
                          ),
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                Text(
                  settings.text(
                    'choose_theme',
                  ),
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight:
                        FontWeight.w800,
                    color: Theme.of(
                      context,
                    )
                        .colorScheme
                        .onSurface,
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                _themeOption(
                  sheetContext,
                  settings,
                  ThemeMode.light,
                  Icons
                      .light_mode_outlined,
                  settings.text('light'),
                ),

                _themeOption(
                  sheetContext,
                  settings,
                  ThemeMode.dark,
                  Icons
                      .dark_mode_outlined,
                  settings.text('dark'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================================================================
  // THEME OPTION
  // ================================================================

  Widget _themeOption(
    BuildContext sheetContext,
    AppSettings settings,
    ThemeMode mode,
    IconData icon,
    String title,
  ) {
    final selected =
        settings.themeMode == mode;

    final colors =
        Theme.of(context).colorScheme;

    return ListTile(
      contentPadding: EdgeInsets.zero,

      leading: Icon(
        icon,
        color: selected
            ? colors.primary
            : colors.onSurface
                .withValues(
                alpha: 0.55,
              ),
      ),

      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: selected
              ? FontWeight.w800
              : FontWeight.w500,
          color: colors.onSurface,
        ),
      ),

      trailing: Icon(
        selected
            ? Icons
                .radio_button_checked_rounded
            : Icons
                .radio_button_off_rounded,
        color: selected
            ? colors.primary
            : colors.onSurface
                .withValues(
                alpha: 0.3,
              ),
      ),

      onTap: () async {
        await settings.setTheme(mode);

        // Jangan panggil onThemeChanged di sini.
        //
        // HomeScreen kamu saat ini punya callback yang
        // melakukan toggle theme lagi. Kalau dipanggil,
        // theme akan berubah dua kali dan kembali ke awal.
        //
        // AppSettings sudah notifyListeners(), jadi
        // MaterialApp akan berubah otomatis.

        if (sheetContext.mounted) {
          Navigator.pop(sheetContext);
        }
      },
    );
  }

  // ================================================================
  // LOGOUT
  // ================================================================

  Future<void> _logout() async {
    if (loggingOut) return;

    final settings =
        context.read<AppSettings>();

    setState(() {
      loggingOut = true;
    });

    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      setState(() {
        currentUser = null;
        profileData = null;
        productCount = 0;
        loggingOut = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            settings.text('logout_success'),
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      debugPrint(
        'LOGOUT ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        loggingOut = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            settings.text('logout_error'),
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    context.watch<AppSettings>();

    if (currentUser == null) {
      return _buildLoggedOut();
    }

    return _buildLoggedIn();
  }

  // ================================================================
  // LOGGED IN
  // ================================================================

  Widget _buildLoggedIn() {
    final settings = context.watch<AppSettings>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildProfileHeader(),
              const SizedBox(height: 18),
              _buildQuickStats(),
              const SizedBox(height: 28),
              Text(
                settings.text('activity'),
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 12),
              _buildActivityCard(),
              const SizedBox(height: 26),
              Text(
                settings.text('account'),
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 12),
              _buildAccountCard(),
              const SizedBox(height: 22),
              _buildLogoutButton(),
            ],
          ),
        ),
      ),
    );
  }

  // LOGGED OUT
  // ================================================================

  Widget _buildLoggedOut() {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 42),
              Text(
                'Ruangmu di Loopify.',
                style: TextStyle(
                  fontSize: 30,
                  height: 1.15,
                  letterSpacing: -1.1,
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Jual barang, temukan hal baru, dan beri barang kesempatan kedua.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.65,
                  color: colors.onSurface.withValues(alpha: 0.62),
                ),
              ),
              const SizedBox(height: 38),
              _buildLoginCard(),
              const SizedBox(height: 38),
              Text(
                'Jelajahi Loopify',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Semua yang bisa kamu lakukan di satu tempat.',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.onSurface.withValues(alpha: 0.55),
                ),
              ),
              const SizedBox(height: 18),
              _buildLoggedOutBenefits(),
              const SizedBox(height: 30),
              _buildRegisterCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader() {
    final colors = Theme.of(context).colorScheme;

    // Sengaja tanpa judul "Profil" agar bagian atas lebih lega.
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.maybePop(context),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
  // ================================================================
  // PROFILE HEADER
  // ================================================================

  Widget _buildProfileHeader() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3158C2),
            Color(0xFF24366F),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3158C2).withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.75),
                width: 1.5,
              ),
            ),
            child: ClipOval(
              child: Container(
                color: const Color(0xFFE8EEFF),
                child: avatarUrl.isNotEmpty
                    ? Image.network(
                        avatarUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : 'L',
                            style: const TextStyle(
                              color: Color(0xFF3158C2),
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : 'L',
                          style: const TextStyle(
                            color: Color(0xFF3158C2),
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: _openEditProfile,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: const Text(
              'Ubah',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DEFAULT AVATAR
  // ================================================================

  Widget _defaultAvatar() {
    final colors =
        Theme.of(context).colorScheme;

    return Center(
      child: Icon(
        Icons.person_outline_rounded,
        color: colors.onSurface
            .withValues(
          alpha: 0.45,
        ),
        size: 34,
      ),
    );
  }

  // ================================================================
  // QUICK STATS
  // ================================================================

  Widget _buildQuickStats() {
    final settings = context.watch<AppSettings>();
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 7),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _quickStat(
              value: loadingProducts ? '…' : productCount.toString(),
              label: settings.text('my_products'),
              onTap: _openSelling,
            ),
          ),
          _statDivider(),
          Expanded(
            child: _quickStat(
              value: rating.toStringAsFixed(1),
              label: settings.text('rating'),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 38,
      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.14),
    );
  }

  Widget _quickStat({
    required String value,
    required String label,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Column(
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface.withValues(alpha: 0.58),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACTIVITY CARD
  // ================================================================

  Widget _buildActivityCard() {
    final settings = context.watch<AppSettings>();
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.10),
        ),
      ),
      child: Column(
        children: [
          _menuItem(
            icon: Icons.inventory_2_outlined,
            title: settings.text('my_products'),
            subtitle: loadingProducts
                ? settings.text('loading_products')
                : '$productCount ${settings.text('products_sold')}',
            onTap: _openSelling,
          ),
          _divider(),
          _menuItem(
            icon: Icons.receipt_long_outlined,
            title: settings.text('purchase_history'),
            subtitle: settings.text('purchase_history_desc'),
            onTap: _openPurchaseHistory,
          ),
          _divider(),
          _menuItem(
            icon: Icons.star_outline_rounded,
            title: settings.text('rating'),
            subtitle: settings.text('rating_desc'),
            trailing: Text(
              rating.toStringAsFixed(1),
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () {},
          ),
          _divider(),
          _menuItem(
            icon: Icons.chat_bubble_outline_rounded,
            title: settings.text('chat'),
            subtitle: settings.text('chat_desc'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  

  // ACCOUNT CARD
  // ================================================================

  Widget _buildAccountCard() {
    final settings = context.watch<AppSettings>();
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.10),
        ),
      ),
      child: Column(
        children: [
          _menuItem(
            icon: Icons.person_outline_rounded,
            title: settings.text('profile_info'),
            subtitle: settings.text('profile_info_desc'),
            onTap: _openEditProfile,
          ),
          _divider(),
          _menuItem(
            icon: Icons.language_rounded,
            title: settings.text('language'),
            subtitle: _languageName(settings.language),
            onTap: _openLanguage,
          ),
          _divider(),
          _menuItem(
            icon: Icons.dark_mode_outlined,
            title: settings.text('theme'),
            subtitle: settings.themeMode == ThemeMode.dark
                ? settings.text('dark')
                : settings.text('light'),
            onTap: _openTheme,
          ),
          _divider(),
          _menuItem(
            icon: Icons.notifications_none_rounded,
            title: settings.text('notifications'),
            subtitle: settings.text('notifications_desc'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  

  // MENU ITEM
  // ================================================================

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                size: 18,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface.withValues(alpha: 0.55),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurface.withValues(alpha: 0.35),
                  size: 20,
                ),
          ],
        ),
      ),
    );
  }

  

  // DIVIDER
  // ================================================================

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 48,
      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.10),
    );
  }

  

  // LOGOUT BUTTON
  // ================================================================

  Widget _buildLogoutButton() {
    final settings =
        context.watch<AppSettings>();

    final colors =
        Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      height: 48,

      child: OutlinedButton(
        onPressed:
            loggingOut ? null : _logout,

        style:
            OutlinedButton.styleFrom(
          foregroundColor:
              const Color(0xFFD45656),

          side: BorderSide(
            color: const Color(
              0xFFD45656,
            ).withValues(
              alpha: 0.35,
            ),
          ),

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              14,
            ),
          ),
        ),

        child: loggingOut
            ? const SizedBox(
                width: 18,
                height: 18,
                child:
                    CircularProgressIndicator(
                  strokeWidth: 2,
                  color:
                      Color(0xFFD45656),
                ),
              )
            : Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [
                  Text(
                    settings.text(
                      'logout',
                    ),
                    style:
                        const TextStyle(
                      fontSize: 11,
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ================================================================
  // LOGGED OUT LOGIN CARD
  // ================================================================

  Widget _buildLoginCard() {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Senang melihatmu di sini',
          style: TextStyle(
            fontSize: 21,
            height: 1.3,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Masuk untuk mengelola profil, melihat transaksi, dan melanjutkan aktivitasmu.',
          style: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: colors.onSurface.withValues(alpha: 0.62),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF20234F),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Masuk ke akun',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  // ================================================================
  // LOGGED OUT BENEFITS
  // ================================================================

  Widget _buildLoggedOutBenefits() {
    return Column(
      children: [
        _simpleBenefit(
          'Jual barang',
          'Beri barang yang masih layak kesempatan baru.',
        ),
        _divider(),
        _simpleBenefit(
          'Temukan barang',
          'Cari barang menarik dari pengguna lain.',
        ),
        _divider(),
        _simpleBenefit(
          'Terhubung',
          'Hubungi penjual dan kelola percakapanmu.',
        ),
      ],
    );
  }

  // ================================================================
  // SIMPLE BENEFIT
  // ================================================================

  Widget _simpleBenefit(String title, String description) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            description,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: colors.onSurface.withValues(alpha: 0.58),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // REGISTER CARD
  // ================================================================

  Widget _buildRegisterCard() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: colors.outline.withValues(alpha: 0.18),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum punya akun?',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gabung dan mulai gunakan Loopify.',
                  style: TextStyle(
                    color: colors.onSurface.withValues(alpha: 0.58),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterScreen()),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF3158C2),
            ),
            child: const Text(
              'Buat akun',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }


}

// ==================================================================
// EDIT PROFILE SCREEN
// ==================================================================

class EditProfileScreen
    extends StatefulWidget {
  final String userId;
  final String initialName;
  final String initialLocation;

  const EditProfileScreen({
    super.key,
    required this.userId,
    required this.initialName,
    required this.initialLocation,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  static const Color primary =
      Color(0xFF3158C2);

  final SupabaseClient supabase =
      Supabase.instance.client;

  late final TextEditingController
      nameController;

  late final TextEditingController
      locationController;

  bool saving = false;

  @override
  void initState() {
    super.initState();

    nameController =
        TextEditingController(
      text: widget.initialName,
    );

    locationController =
        TextEditingController(
      text: widget.initialLocation,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    super.dispose();
  }

  // ================================================================
  // SAVE
  // ================================================================

  Future<void> _saveProfile() async {
    final settings =
        context.read<AppSettings>();

    final name =
        nameController.text.trim();

    final location =
        locationController.text.trim();

    if (name.isEmpty) {
      _showMessage(
        settings.text(
          'name_required',
        ),
      );
      return;
    }

    if (saving) return;

    setState(() {
      saving = true;
    });

    try {
      await supabase
          .from('profiles')
          .update({
        'full_name': name,
        'location': location.isEmpty
            ? null
            : location,
      }).eq(
        'id',
        widget.userId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            settings.text(
              'profile_updated',
            ),
          ),
          behavior:
              SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      debugPrint(
        'UPDATE PROFILE ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        saving = false;
      });

      _showMessage(
        settings.text(
          'profile_update_failed',
        ),
      );
    }
  }

  // ================================================================
  // SHOW MESSAGE
  // ================================================================

  void _showMessage(
    String message,
  ) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content:
            Text(message),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  // ================================================================
  // BUILD
  // ================================================================

  @override
  Widget build(BuildContext context) {
    final settings =
        context.watch<AppSettings>();

    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    final user =
        supabase.auth.currentUser;

    return Scaffold(
      backgroundColor:
          theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor:
            theme.scaffoldBackgroundColor,

        foregroundColor:
            colors.onSurface,

        elevation: 0,

        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },

          icon: Icon(
            Icons
                .arrow_back_ios_new_rounded,
            color:
                colors.onSurface,
            size: 18,
          ),
        ),

        title: Text(
          settings.text(
            'profile_info',
          ),

          style: TextStyle(
            color:
                colors.onSurface,
            fontSize: 17,
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),

      body:
          SingleChildScrollView(
        padding:
            const EdgeInsets.fromLTRB(
          18,
          12,
          18,
          30,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            // --------------------------------------------------------
            // AVATAR
            // --------------------------------------------------------

            Center(
              child: Container(
                width: 82,
                height: 82,

                decoration:
                    BoxDecoration(
                  color: colors.onSurface
                      .withValues(
                    alpha: 0.06,
                  ),
                  shape:
                      BoxShape.circle,
                ),

                child: Icon(
                  Icons
                      .person_outline_rounded,
                  color: colors.onSurface
                      .withValues(
                    alpha: 0.45,
                  ),
                  size: 42,
                ),
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Center(
              child: Text(
                settings.text(
                  'account_information',
                ),

                style: TextStyle(
                  color:
                      colors.onSurface,
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // --------------------------------------------------------
            // NAME
            // --------------------------------------------------------

            Text(
              settings.text(
                'name',
              ),

              style: TextStyle(
                color:
                    colors.onSurface,
                fontSize: 11,
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 7,
            ),

            _textField(
              controller:
                  nameController,

              hint: settings.text(
                'enter_name',
              ),

              icon:
                  Icons
                      .person_outline_rounded,
            ),

            const SizedBox(
              height: 18,
            ),

            // --------------------------------------------------------
            // EMAIL
            // --------------------------------------------------------

            Text(
              'Email',

              style: TextStyle(
                color:
                    colors.onSurface,
                fontSize: 11,
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 7,
            ),

            _disabledField(
              value:
                  user?.email ?? '',

              icon:
                  Icons
                      .email_outlined,
            ),

            const SizedBox(
              height: 18,
            ),

            // --------------------------------------------------------
            // LOCATION
            // --------------------------------------------------------

            Text(
              settings.text(
                'location',
              ),

              style: TextStyle(
                color:
                    colors.onSurface,
                fontSize: 11,
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 7,
            ),

            _textField(
              controller:
                  locationController,

              hint: settings.text(
                'enter_location',
              ),

              icon:
                  Icons
                      .location_on_outlined,
            ),

            const SizedBox(
              height: 30,
            ),

            // --------------------------------------------------------
            // SAVE
            // --------------------------------------------------------

            SizedBox(
              width:
                  double.infinity,

              height: 51,

              child:
                  ElevatedButton(
                onPressed: saving
                    ? null
                    : _saveProfile,

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      colors.primary,

                  foregroundColor:
                      Colors.white,

                  disabledBackgroundColor:
                      colors.primary
                          .withValues(
                    alpha: 0.55,
                  ),

                  elevation: 0,

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      15,
                    ),
                  ),
                ),

                child: saving
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child:
                            CircularProgressIndicator(
                          strokeWidth:
                              2,
                          color:
                              Colors.white,
                        ),
                      )
                    : Text(
                        settings.text(
                          'save_changes',
                        ),

                        style:
                            const TextStyle(
                          fontSize:
                              11.5,
                          fontWeight:
                              FontWeight
                                  .w800,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // TEXT FIELD
  // ================================================================

  Widget _textField({
    required TextEditingController
        controller,
    required String hint,
    required IconData icon,
  }) {
    final colors =
        Theme.of(context).colorScheme;

    return TextField(
      controller:
          controller,

      style: TextStyle(
        color:
            colors.onSurface,
        fontSize: 11,
        fontWeight:
            FontWeight.w600,
      ),

      decoration:
          InputDecoration(
        prefixIcon:
            Icon(
          icon,
          color: colors.onSurface
              .withValues(
            alpha: 0.55,
          ),
          size: 19,
        ),

        hintText:
            hint,

        hintStyle:
            TextStyle(
          color: colors.onSurface
              .withValues(
            alpha: 0.35,
          ),
          fontSize: 10.5,
        ),

        filled: true,

        fillColor:
            colors.surface,

        contentPadding:
            const EdgeInsets
                .symmetric(
          horizontal: 14,
          vertical: 14,
        ),

        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            14,
          ),
          borderSide:
              BorderSide(
            color: colors.outline
                .withValues(
              alpha: 0.2,
            ),
          ),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            14,
          ),
          borderSide:
              BorderSide(
            color: colors.outline
                .withValues(
              alpha: 0.2,
            ),
          ),
        ),

        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            14,
          ),
          borderSide:
              BorderSide(
            color:
                colors.primary,
            width: 1.3,
          ),
        ),
      ),
    );
  }

  // ================================================================
  // DISABLED FIELD
  // ================================================================

  Widget _disabledField({
    required String value,
    required IconData icon,
  }) {
    final colors =
        Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),

      decoration:
          BoxDecoration(
        color: colors.onSurface
            .withValues(
          alpha: 0.05,
        ),

        borderRadius:
            BorderRadius.circular(
          14,
        ),

        border: Border.all(
          color: colors.outline
              .withValues(
            alpha: 0.15,
          ),
        ),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            color: colors.onSurface
                .withValues(
              alpha: 0.55,
            ),
            size: 19,
          ),

          const SizedBox(
            width: 11,
          ),

          Expanded(
            child: Text(
              value,

              style: TextStyle(
                color: colors.onSurface
                    .withValues(
                  alpha: 0.55,
                ),
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}