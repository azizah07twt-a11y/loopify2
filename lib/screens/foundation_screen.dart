import 'package:flutter/material.dart';

import '../models/foundation.dart';
import '../services/foundation_service.dart';
import 'add_foundation_screen.dart';
import 'foundation_detail_screen.dart';

class FoundationScreen extends StatefulWidget {
  const FoundationScreen({super.key});

  @override
  State<FoundationScreen> createState() => _FoundationScreenState();
}

class _FoundationScreenState extends State<FoundationScreen> {
  static const Color primary = Color(0xFF3157BD);
  static const Color background = Color(0xFFF7F8FC);
  static const Color textDark = Color(0xFF20263A);
  static const Color textMuted = Color(0xFF858CA0);
  static const Color borderColor = Color(0xFFE5E8F0);
  static const Color softBlue = Color(0xFFEBEFFF);
  static const Color softGreen = Color(0xFFE0F4EB);
  static const Color green = Color(0xFF26966A);

  final FoundationService _service = FoundationService();
  final TextEditingController _searchController =
      TextEditingController();

  List<Foundation> foundations = [];
  List<Foundation> filteredFoundations = [];

  bool isLoading = true;
  String selectedFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterFoundations);
    loadFoundations();
  }

  Future<void> loadFoundations() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final result = await _service.getVerifiedFoundations();

      if (!mounted) return;

      setState(() {
        foundations = result;
        isLoading = false;
      });

      _filterFoundations();
    } catch (e) {
      debugPrint('Gagal memuat yayasan: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Yayasan belum dapat dimuat. Coba lagi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _filterFoundations() {
    final query = _searchController.text.trim().toLowerCase();

    final result = foundations.where((foundation) {
      final name = foundation.name.toLowerCase();
      final city = foundation.city.toLowerCase();
      final description = foundation.description.toLowerCase();

      final matchesSearch = name.contains(query) ||
          city.contains(query) ||
          description.contains(query);

      final matchesCity = selectedFilter != 'Malang' ||
          city.contains('malang');

      return matchesSearch && matchesCity;
    }).toList();

    if (!mounted) return;

    setState(() {
      filteredFoundations = result;
    });
  }

  void _changeFilter(String filter) {
    setState(() {
      selectedFilter = filter;
    });

    _filterFoundations();
  }

  Future<void> _openAddFoundation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddFoundationScreen(),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await loadFoundations();
    }
  }

  Future<void> _openFoundation(Foundation foundation) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoundationDetailScreen(
          foundation: foundation,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterFoundations);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              color: primary,
              onRefresh: loadFoundations,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      100,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          _buildHeader(),
                          const SizedBox(height: 24),
                          _buildSearchField(),
                          const SizedBox(height: 22),
                          _buildHighlight(),
                          const SizedBox(height: 26),
                          _buildSectionHeader(),
                          const SizedBox(height: 16),
                          _buildFilters(),
                          const SizedBox(height: 15),
                          _buildFoundationContent(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: SafeArea(
                top: false,
                child: _buildAddButton(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () => Navigator.maybePop(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: borderColor),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                '‹',
                style: TextStyle(
                  color: textDark,
                  fontSize: 32,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        const Text(
          'Yayasan',
          style: TextStyle(
            color: textDark,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: TextField(
        controller: _searchController,
        textAlignVertical: TextAlignVertical.center,
        style: const TextStyle(
          color: textDark,
          fontSize: 13,
        ),
        decoration: InputDecoration(
          hintText: 'Cari yayasan atau kota...',
          hintStyle: const TextStyle(
            color: textMuted,
            fontSize: 12,
          ),
          prefixIcon: const SizedBox(
            width: 55,
            child: Center(
              child: Text(
                'Cari',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 55,
            minHeight: 52,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? TextButton(
                  onPressed: _searchController.clear,
                  child: const Text(
                    'Hapus',
                    style: TextStyle(
                      color: primary,
                      fontSize: 11,
                    ),
                  ),
                )
              : null,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 0,
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildHighlight() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 21,
        vertical: 23,
      ),
      decoration: BoxDecoration(
        color: softBlue,
        borderRadius: BorderRadius.circular(23),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Berbagi dengan lebih berarti',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Temukan yayasan yang tepat untuk menyalurkan donasimu.',
            style: TextStyle(
              color: textMuted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Yayasan terverifikasi',
                style: TextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Pilih yayasan untuk berdonasi.',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: softGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            '${filteredFoundations.length} yayasan',
            style: const TextStyle(
              color: green,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 39,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _filterChip('Semua'),
          const SizedBox(width: 9),
          _filterChip('Malang'),
          const SizedBox(width: 9),
          _filterChip('Terverifikasi'),
        ],
      ),
    );
  }

  Widget _filterChip(String label) {
    final isSelected = selectedFilter == label;

    return Material(
      color: isSelected ? primary : Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: () {
          _changeFilter(
            label == 'Terverifikasi' ? 'Semua' : label,
          );
        },
        borderRadius: BorderRadius.circular(13),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isSelected ? primary : borderColor,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : textDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFoundationContent() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 50),
        child: Center(
          child: CircularProgressIndicator(
            color: primary,
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (filteredFoundations.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: filteredFoundations.map((foundation) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: _buildFoundationCard(foundation),
        );
      }).toList(),
    );
  }

  Widget _buildFoundationCard(Foundation foundation) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => _openFoundation(foundation),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: softBlue,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: foundation.logoUrl.isNotEmpty
                        ? Image.network(
                            foundation.logoUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildInitial(foundation.name),
                          )
                        : _buildInitial(foundation.name),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          foundation.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textDark,
                            fontSize: 15,
                            height: 1.3,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          foundation.city.isEmpty
                              ? 'Lokasi belum tersedia'
                              : foundation.city,
                          style: const TextStyle(
                            color: primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          foundation.description.isEmpty
                              ? 'Bersama membangun kepedulian.'
                              : foundation.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: textMuted,
                            fontSize: 11,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F9FC),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text(
                  'Sudah diverifikasi Loopify',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitial(String name) {
    final initial = name.trim().isEmpty
        ? 'Y'
        : name.trim().substring(0, 1).toUpperCase();

    return Text(
      initial,
      style: const TextStyle(
        color: primary,
        fontSize: 23,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 32,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          const Text(
            'Belum ada hasil',
            style: TextStyle(
              color: textDark,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Coba kata kunci lain atau ubah filter pencarian.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textMuted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              _searchController.clear();
              _changeFilter('Semua');
            },
            child: const Text(
              'Reset pencarian',
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return Material(
      color: primary,
      borderRadius: BorderRadius.circular(18),
      elevation: 6,
      shadowColor: primary.withOpacity(0.2),
      child: InkWell(
        onTap: _openAddFoundation,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 55,
          height: 55,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Text(
            '+',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w400,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
