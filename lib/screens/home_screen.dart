import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';
import '../models/banner_model.dart';
import '../models/category.dart';
import '../services/app_settings.dart';
import '../services/home_services.dart';
import '../widgets/product_card.dart';
import '../widgets/category_item.dart';
import 'category_screen.dart';
import 'chat_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'sell_product_screen.dart';
import 'seller/seller_verification_page.dart';
import '../services/seller_verification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeService _homeService = HomeService();

  final TextEditingController _searchController =
      TextEditingController();

  List<Product> products = [];
  List<Product> filteredProducts = [];
  List<BannerModel> banners = [];
  List<Category> categories = [];

  bool isLoading = true;
  bool isBannerLoading = true;
  bool isCategoryLoading = true;

  @override
  void initState() {
    super.initState();

    loadHomeData();
    fetchCategories();

    _searchController.addListener(searchProducts);
  }

  Future<void> loadHomeData() async {
    await Future.wait([
      loadProducts(),
      loadBanners(),
    ]);
  }

  Future<void> fetchCategories() async {
    try {
      final response = await Supabase.instance.client
          .from('categories')
          .select('id, name')
          .order('id');

      if (!mounted) return;

      setState(() {
        categories = response
            .map<Category>(
              (item) => Category.fromMap(item),
            )
            .toList();

        isCategoryLoading = false;
      });
    } catch (e) {
      debugPrint('Error mengambil kategori: $e');

      if (!mounted) return;

      setState(() {
        isCategoryLoading = false;
      });
    }
  }

  Future<void> loadProducts() async {
    try {
      if (mounted && products.isEmpty) {
        setState(() {
          isLoading = true;
        });
      }

      final result = await _homeService.getProducts();

      if (!mounted) return;

      setState(() {
        products = result;
        isLoading = false;
      });

      searchProducts();
    } catch (e) {
      debugPrint('Error mengambil produk: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadBanners() async {
    try {
      if (mounted) {
        setState(() {
          isBannerLoading = true;
        });
      }

      final result = await _homeService.getBanners();

      if (!mounted) return;

      setState(() {
        banners = result;
        isBannerLoading = false;
      });

      debugPrint('Banner berhasil dimuat: ${banners.length}');

      for (final banner in banners) {
        debugPrint('Banner: ${banner.imageUrl}');
      }
    } catch (e) {
      debugPrint('Error mengambil banner: $e');

      if (!mounted) return;

      setState(() {
        banners = [];
        isBannerLoading = false;
      });
    }
  }

  Future<void> openSellProduct() async {
    try {
      final verificationService = SellerVerificationService();
      final verification =
          await verificationService.getVerificationStatus();

      if (!mounted) return;

      if (verification == null ||
          verification['status'] == 'rejected') {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SellerVerificationPage(),
          ),
        );

        if (result == true && mounted) {
          await openSellProduct();
        }

        return;
      }

      final status = verification['status'];

      if (status == 'pending') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Pengajuan verifikasi kamu masih menunggu persetujuan admin.',
            ),
          ),
        );
        return;
      }

      if (status == 'approved') {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SellProductScreen(),
          ),
        );

        if (result == true && mounted) {
          await loadProducts();
        }

        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Status verifikasi belum valid. Silakan periksa pengajuan verifikasi kamu.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memeriksa verifikasi penjual: $e'),
        ),
      );
    }
  }

  void openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryProductsScreen(
          categoryId: category.id,
          categoryName: category.name,
        ),
      ),
    );
  }

  void searchProducts() {
    final query =
        _searchController.text.toLowerCase().trim();

    final result = products.where((product) {
      final name = product.name.toLowerCase();
      final location = product.location.toLowerCase();

      return name.contains(query) ||
          location.contains(query);
    }).toList();

    if (!mounted) return;

    setState(() {
      filteredProducts = result;
    });
  }

  void handleProfileNavigation() {
    final user =
        Supabase.instance.client.auth.currentUser;

    if (user == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        ),
      );
    }
  }

  void openProfile() {
    handleProfileNavigation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user =
        Supabase.instance.client.auth.currentUser;

    final userName =
        user?.userMetadata?['full_name'] ??
        user?.userMetadata?['name'] ??
        user?.email?.split('@').first;

    final settings = context.watch<AppSettings>();

    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final featuredProducts =
        filteredProducts.take(3).toList();

    final weeklyProducts = filteredProducts;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xff101114)
          : Colors.white,

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadHomeData,
          color: const Color(0xff2949A8),

          child: CustomScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),

            slivers: [
              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  17,
                  22,
                  17,
                  0,
                ),

                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [
                            Text(
                              userName == null ||
                                      userName.trim().isEmpty
                                  ? 'Halo'
                                  : 'Halo, $userName',

                              style: TextStyle(
                                fontSize: 20,
                                fontWeight:
                                    FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : const Color(
                                        0xff202124,
                                      ),
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              settings.text(
                                        'home_subtitle',
                                      ) ==
                                      'home_subtitle'
                                  ? 'Yuk, temukan barang impianmu hari ini'
                                  : settings.text(
                                      'home_subtitle',
                                    ),

                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.white60
                                    : const Color(
                                        0xff777777,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Icon(
                        Icons.notifications_none_rounded,
                        size: 19,
                        color: isDark
                            ? Colors.white
                            : const Color(0xff333333),
                      ),

                      const SizedBox(width: 13),

                      GestureDetector(
                        onTap: openProfile,

                        child: Container(
                          width: 31,
                          height: 31,

                          decoration:
                              const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xffE8E8E8),
                          ),

                          child: Icon(
                            Icons.person,
                            size: 19,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  17,
                  13,
                  17,
                  0,
                ),

                sliver: SliverToBoxAdapter(
                  child: Container(
                    height: 34,

                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xff202126)
                          : Colors.white,

                      borderRadius:
                          BorderRadius.circular(20),

                      border: Border.all(
                        color: isDark
                            ? Colors.white12
                            : const Color(0xffE4E4E4),
                        width: 0.8,
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),

                    child: TextField(
                      controller: _searchController,

                      textAlignVertical:
                          TextAlignVertical.center,

                      decoration: InputDecoration(
                        hintText: settings.text(
                          'mulai cari barang disini...',
                        ),

                        hintStyle: const TextStyle(
                          fontSize: 10,
                          color: Color(0xff999999),
                        ),

                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 21,
                          color: Color(0xff555555),
                        ),

                        border: InputBorder.none,

                        contentPadding:
                            const EdgeInsets.only(
                          left: 0,
                          right: 16,
                          top: 0,
                          bottom: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  17,
                  14,
                  17,
                  0,
                ),

                sliver: SliverToBoxAdapter(
                  child: isBannerLoading
                      ? const SizedBox(
                          height: 150,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Color(0xff2949A8),
                            ),
                          ),
                        )
                      : banners.isEmpty
                          ? const SizedBox.shrink()
                          : HomeBanner(
                              banners: banners,
                            ),
                ),
              ),

              if (!isCategoryLoading &&
                  categories.isNotEmpty) ...[
                SliverPadding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    17,
                    23,
                    17,
                    12,
                  ),

                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            settings.language == 'en'
                                ? 'Categories'
                                : 'Kategori',

                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xff222222),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 88,

                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,

                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 17,
                      ),

                      itemCount: categories.length,

                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 12),

                      itemBuilder: (context, index) {
                        final category = categories[index];

                        final displayName =
                            settings.language == 'en'
                                ? _translateCategory(
                                    category.name,
                                  )
                                : category.name;

                        return GestureDetector(
                          onTap: () =>
                              openCategory(category),

                          child: SizedBox(
                            width: 70,

                            child: CategoryItem(
                              name: displayName,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  17,
                  22,
                  17,
                  10,
                ),

                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          settings.text(
                                    'featured_products',
                                  ) ==
                                  'featured_products'
                              ? 'Baru Ditambahkan'
                              : settings.text(
                                  'featured_products',
                                ),

                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? Colors.white
                                : const Color(0xff222222),
                          ),
                        ),
                      ),

                      Text(
                        settings.text('see_all') == 'see_all'
                            ? 'Lihat Semua'
                            : settings.text('see_all'),

                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: Color(0xff2949A8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(30),

                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xff2949A8),
                      ),
                    ),
                  ),
                )
              else if (featuredProducts.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(30),

                    child: Center(
                      child: Text(
                        settings.text('no_products') ==
                                'no_products'
                            ? 'Belum ada produk'
                            : settings.text('no_products'),

                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? Colors.white54
                              : Colors.black45,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 137,

                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,

                      padding:
                          const EdgeInsets.symmetric(
                        horizontal: 17,
                      ),

                      itemCount: featuredProducts.length,

                      separatorBuilder: (_, __) =>
                          const SizedBox(width: 6),

                      itemBuilder: (context, index) {
                        return SizedBox(
                          width: 94,

                          child: ProductCard(
                            product: featuredProducts[index],
                          ),
                        );
                      },
                    ),
                  ),
                ),

              SliverPadding(
                padding:
                    const EdgeInsets.fromLTRB(
                  17,
                  25,
                  17,
                  10,
                ),

                sliver: SliverToBoxAdapter(
                  child: Text(
                    settings.text('weekly_products') ==
                            'weekly_products'
                        ? 'Jelajahi Barang Lainnya'
                        : settings.text('weekly_products'),

                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? Colors.white
                          : const Color(0xff222222),
                    ),
                  ),
                ),
              ),

              if (!isLoading &&
                  weeklyProducts.isNotEmpty)
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 17,
                  ),

                  sliver: SliverGrid(
                    delegate:
                        SliverChildBuilderDelegate(
                      (context, index) {
                        return ProductCard(
                          product: weeklyProducts[index],
                        );
                      },

                      childCount: weeklyProducts.length,
                    ),

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 7,
                      childAspectRatio: 0.76,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 25),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Container(
        height: 58,

        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xff15161A)
              : Colors.white,

          border: Border(
            top: BorderSide(
              color: isDark
                  ? Colors.white12
                  : const Color(0xffEEEEEE),
            ),
          ),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,

          children: [
            _BottomItem(
              icon: Icons.home_rounded,
              label: 'Beranda',
              active: true,
              onTap: () {},
            ),

            GestureDetector(
              onTap: openSellProduct,

              child: Container(
                width: 40,
                height: 40,

                decoration: const BoxDecoration(
                  color: Color(0xff20234F),
                  shape: BoxShape.circle,

                  boxShadow: [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),

                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),

            _BottomItem(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'Pesan',
              active: false,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChatScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _translateCategory(String name) {
    switch (name.toLowerCase()) {
      case 'barang elektronik':
        return 'Electronics';
      case 'kendaraan':
        return 'Vehicles';
      case 'hobi':
        return 'Hobbies';
      case 'furniture':
        return 'Furniture';
      case 'fashion':
        return 'Fashion';
      default:
        return name;
    }
  }
}

class HomeBanner extends StatefulWidget {
  final List<BannerModel> banners;

  const HomeBanner({
    super.key,
    required this.banners,
  });

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  final PageController controller = PageController();

  Timer? timer;

  int currentPage = 0;

  void startAutoScroll() {
    timer?.cancel();

    if (widget.banners.length <= 1) {
      return;
    }

    timer = Timer.periodic(
      const Duration(seconds: 4),
      (_) {
        if (!mounted ||
            !controller.hasClients ||
            widget.banners.isEmpty) {
          return;
        }

        currentPage++;

        if (currentPage >= widget.banners.length) {
          currentPage = 0;
        }

        controller.animateToPage(
          currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    startAutoScroll();
  }

  @override
  void didUpdateWidget(
    covariant HomeBanner oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.banners.length !=
        widget.banners.length) {
      currentPage = 0;

      if (controller.hasClients) {
        controller.jumpToPage(0);
      }
    }

    startAutoScroll();
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    if (widget.banners.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        SizedBox(
          height: 150,

          child: PageView.builder(
            controller: controller,
            itemCount: widget.banners.length,

            onPageChanged: (index) {
              if (!mounted) return;

              setState(() {
                currentPage = index;
              });
            },

            itemBuilder: (context, index) {
              final banner = widget.banners[index];

              return Container(
                width: double.infinity,
                height: 145,

                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xff202126)
                      : const Color(0xffF3F5FA),
                  borderRadius: BorderRadius.circular(8),
                ),

                clipBehavior: Clip.antiAlias,

                child: Image.network(
                  banner.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 145,

                  loadingBuilder: (
                    context,
                    child,
                    loadingProgress,
                  ) {
                    if (loadingProgress == null) {
                      return child;
                    }

                    return Center(
                      child: CircularProgressIndicator(
                        color: const Color(0xff2949A8),
                        value: loadingProgress.expectedTotalBytes !=
                                null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },

                  errorBuilder: (
                    context,
                    error,
                    stackTrace,
                  ) {
                    debugPrint(
                      'Gagal memuat banner: ${banner.imageUrl}',
                    );

                    return Container(
                      color: isDark
                          ? const Color(0xff202126)
                          : const Color(0xffEEF3FF),

                      alignment: Alignment.center,

                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [
                          Icon(
                            Icons.broken_image_outlined,
                            size: 30,
                            color: isDark
                                ? Colors.white54
                                : const Color(0xff2949A8),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            'Banner tidak dapat dimuat',
                            textAlign: TextAlign.center,

                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xff2949A8),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),

        if (widget.banners.length > 1)
          const SizedBox(height: 5),

        if (widget.banners.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,

            children: List.generate(
              widget.banners.length,
              (index) {
                final active = index == currentPage;

                return AnimatedContainer(
                  duration:
                      const Duration(milliseconds: 250),

                  width: active ? 13 : 4,
                  height: 4,

                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 2,
                  ),

                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xff2949A8)
                        : const Color(0xffC9D0E0),

                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _BottomItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _BottomItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,

      child: SizedBox(
        width: 55,

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              size: 17,

              color: active
                  ? const Color(0xff20234F)
                  : const Color(0xffA0A0A0),
            ),

            const SizedBox(height: 3),

            Text(
              label,

              style: TextStyle(
                fontSize: 9,

                fontWeight: active
                    ? FontWeight.w700
                    : FontWeight.w500,

                color: active
                    ? const Color(0xff20234F)
                    : const Color(0xffA0A0A0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}