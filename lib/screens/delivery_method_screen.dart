import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/foundation.dart';
import '../services/rajaongkir_service.dart';

class DeliveryMethodScreen extends StatefulWidget {
  final Foundation foundation;
  final String? donationId;

  const DeliveryMethodScreen({
    super.key,
    required this.foundation,
    this.donationId,
  });

  @override
  State<DeliveryMethodScreen> createState() =>
      _DeliveryMethodScreenState();
}

class _DeliveryMethodScreenState
    extends State<DeliveryMethodScreen> {
  static const darkBlue = Color(0xff2949A8);
  static const background = Color(0xffF7F8FC);
  static const mutedText = Color(0xff7B8190);

  final RajaOngkirService _rajaOngkirService =
      RajaOngkirService();

  final addressController =
      TextEditingController();

  final destinationController =
      TextEditingController();

  String selectedMethod = 'foundation_pickup';

  bool loading = false;
  bool searchingDestination = false;
  bool calculatingShipping = false;

  List<Map<String, dynamic>> destinations = [];

  Map<String, dynamic>? selectedDestination;

  List<Map<String, dynamic>> shippingOptions = [];

  Map<String, dynamic>? selectedShipping;

  int packageWeight = 1000;

  // ============================================================
  // SAVE DELIVERY
  // ============================================================

  Future<void> saveDelivery() async {
    if (selectedMethod == 'foundation_pickup' &&
        addressController.text.trim().isEmpty) {
      _showMessage(
        'Masukkan alamat penjemputan terlebih dahulu.',
      );
      return;
    }

    if (selectedMethod == 'courier') {
      if (selectedDestination == null) {
        _showMessage(
          'Pilih lokasi tujuan terlebih dahulu.',
        );
        return;
      }

      if (selectedShipping == null) {
        _showMessage(
          'Pilih layanan kurir terlebih dahulu.',
        );
        return;
      }
    }

    setState(() {
      loading = true;
    });

    try {
      await Supabase.instance.client
          .from('donation_deliveries')
          .insert({
        'donation_id': widget.donationId,
        'delivery_method': selectedMethod,
        'pickup_address':
            addressController.text.trim(),
        'status': 'waiting',
      });

      if (!mounted) return;

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Donasi berhasil dibuat 🎉',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            selectedMethod == 'foundation_pickup'
                ? 'Permintaan penjemputan sudah dikirim ke yayasan.'
                : selectedMethod == 'self_delivery'
                    ? 'Silakan antar barang ke alamat yayasan.'
                    : 'Pilihan kurir sudah disimpan. Silakan kirim barang menggunakan layanan yang dipilih.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);

                Navigator.popUntil(
                  context,
                  (route) => route.isFirst,
                );
              },
              child: const Text(
                'Selesai',
                style: TextStyle(
                  color: darkBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Gagal menyimpan: $e',
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  // ============================================================
  // SEARCH DESTINATION
  // ============================================================

  Future<void> searchDestination(
    String value,
  ) async {
    if (value.trim().length < 3) {
      setState(() {
        destinations = [];
      });
      return;
    }

    setState(() {
      searchingDestination = true;
    });

    try {
      final results =
          await _rajaOngkirService.searchDestination(
        value.trim(),
      );

      if (!mounted) return;

      setState(() {
        destinations = results;
        searchingDestination = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        searchingDestination = false;
        destinations = [];
      });

      _showMessage(
        'Gagal mencari lokasi: $e',
      );
    }
  }

  // ============================================================
  // CALCULATE SHIPPING
  // ============================================================

  Future<void> calculateShipping() async {
    if (selectedDestination == null) {
      _showMessage(
        'Pilih lokasi tujuan terlebih dahulu.',
      );
      return;
    }

    if (packageWeight <= 0) {
      _showMessage(
        'Berat barang tidak valid.',
      );
      return;
    }

    setState(() {
      calculatingShipping = true;
      shippingOptions = [];
      selectedShipping = null;
    });

    try {
      // Cari lokasi yayasan untuk dijadikan origin.
      final originResults =
          await _rajaOngkirService.searchDestination(
        widget.foundation.city,
      );

      if (originResults.isEmpty) {
        throw Exception(
          'Lokasi yayasan tidak ditemukan di RajaOngkir.',
        );
      }

      final originId = int.parse(
        originResults.first['id'].toString(),
      );

      final destinationId = int.parse(
        selectedDestination!['id'].toString(),
      );

      final results =
          await _rajaOngkirService.calculateShipping(
        origin: originId,
        destination: destinationId,
        weight: packageWeight,
        courier:
            'jne:jnt:sicepat:ide:sap:ninja:tiki:lion:anteraja:pos:wahana',
      );

      if (!mounted) return;

      setState(() {
        shippingOptions = results;
        calculatingShipping = false;
      });

      if (results.isEmpty) {
        _showMessage(
          'Tidak ada layanan kurir untuk rute ini.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        calculatingShipping = false;
      });

      _showMessage(
        'Gagal mendapatkan ongkir: $e',
      );
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
          ),
        ),

        title: const Text(
          'Pengiriman',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),

        centerTitle: false,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            20,
            4,
            20,
            120,
          ),
          children: [
            _foundationHeader(),

            const SizedBox(height: 28),

            const Text(
              'Pilih metode pengiriman',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Tentukan cara barangmu sampai ke yayasan.',
              style: TextStyle(
                color: mutedText,
                fontSize: 14,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 18),

            _method(
              value: 'foundation_pickup',
              icon: Icons.local_shipping_rounded,
              title: 'Dijemput yayasan',
              subtitle:
                  'Yayasan mengambil barang dari alamatmu.',
            ),

            _method(
              value: 'self_delivery',
              icon: Icons.directions_car_filled_rounded,
              title: 'Antar sendiri',
              subtitle:
                  'Antarkan barang langsung ke yayasan.',
            ),

            _method(
              value: 'courier',
              icon: Icons.inventory_2_rounded,
              title: 'Kurir / ekspedisi',
              subtitle:
                  'Gunakan layanan kurir yang tersedia.',
            ),

            const SizedBox(height: 8),

            if (selectedMethod ==
                'foundation_pickup')
              _pickupSection(),

            if (selectedMethod ==
                'self_delivery')
              _selfDeliverySection(),

            if (selectedMethod == 'courier')
              _courierSection(),

            const SizedBox(height: 24),
          ],
        ),
      ),

      bottomNavigationBar: _bottomButton(),
    );
  }

  // ============================================================
  // FOUNDATION HEADER
  // ============================================================

  Widget _foundationHeader() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xffE7EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.025,
            ),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xffEEF3FF),
              borderRadius:
                  BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: darkBlue,
              size: 26,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  widget.foundation.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 14,
                      color: mutedText,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.foundation.city,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: mutedText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xffEEF3FF),
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.verified_rounded,
                  size: 14,
                  color: darkBlue,
                ),
                SizedBox(width: 4),
                Text(
                  'Terverifikasi',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // METHOD CARD
  // ============================================================

  Widget _method({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected =
        selectedMethod == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = value;

          if (value != 'courier') {
            shippingOptions = [];
            selectedShipping = null;
            selectedDestination = null;
            destinations = [];
          }
        });
      },

      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 220),
        curve: Curves.easeOut,

        margin:
            const EdgeInsets.only(bottom: 10),

        padding:
            const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: selected
              ? const Color(0xffEEF3FF)
              : Colors.white,

          borderRadius:
              BorderRadius.circular(20),

          border: Border.all(
            color: selected
                ? darkBlue
                : const Color(0xffE6E9F0),
            width: selected ? 1.4 : 1,
          ),

          boxShadow: selected
              ? [
                  BoxShadow(
                    color: darkBlue.withValues(
                      alpha: 0.07,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),

        child: Row(
          children: [
            AnimatedContainer(
              duration:
                  const Duration(milliseconds: 220),

              width: 50,
              height: 50,

              decoration: BoxDecoration(
                color: selected
                    ? darkBlue
                    : const Color(0xffF0F4FF),
                borderRadius:
                    BorderRadius.circular(16),
              ),

              child: Icon(
                icon,
                color: selected
                    ? Colors.white
                    : darkBlue,
                size: 24,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: mutedText,
                      fontSize: 12.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            AnimatedContainer(
              duration:
                  const Duration(milliseconds: 200),

              width: 22,
              height: 22,

              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? darkBlue
                    : Colors.transparent,
                border: Border.all(
                  color: selected
                      ? darkBlue
                      : const Color(0xffC9CDD6),
                  width: 1.8,
                ),
              ),

              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PICKUP
  // ============================================================

  Widget _pickupSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.location_on_rounded,
            title: 'Alamat penjemputan',
            subtitle:
                'Yayasan akan mengambil barang dari lokasi ini.',
          ),

          const SizedBox(height: 18),

          TextField(
            controller: addressController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Contoh: Jl. Tanimbar No. 22, Malang...',
              hintStyle: const TextStyle(
                color: Color(0xffA2A7B3),
                fontSize: 13,
              ),
              filled: true,
              fillColor:
                  const Color(0xffF7F8FC),
              contentPadding:
                  const EdgeInsets.all(16),
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SELF DELIVERY
  // ============================================================

  Widget _selfDeliverySection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.location_on_rounded,
            title: 'Lokasi yayasan',
            subtitle:
                'Antarkan barang ke alamat berikut.',
          ),

          const SizedBox(height: 16),

          Container(
            padding:
                const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color:
                  const Color(0xffF7F8FC),
              borderRadius:
                  BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration:
                      BoxDecoration(
                    color:
                        const Color(0xffEAF0FF),
                    borderRadius:
                        BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: darkBlue,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    widget.foundation.address,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COURIER
  // ============================================================

  Widget _courierSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.local_shipping_rounded,
            title: 'Pengiriman dengan kurir',
            subtitle:
                'Cari tujuan dan bandingkan ongkir yang tersedia.',
          ),

          const SizedBox(height: 20),

          const Text(
            'Lokasi tujuan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 9),

          Container(
            decoration: BoxDecoration(
              color:
                  const Color(0xffF7F8FC),
              borderRadius:
                  BorderRadius.circular(16),
              border: Border.all(
                color:
                    const Color(0xffE8EBF2),
              ),
            ),
            child: TextField(
              controller:
                  destinationController,
              onChanged:
                  searchDestination,
              decoration:
                  InputDecoration(
                hintText:
                    'Cari kota atau kecamatan...',
                hintStyle:
                    const TextStyle(
                  color:
                      Color(0xffA2A7B3),
                  fontSize: 13,
                ),
                prefixIcon:
                    const Icon(
                  Icons.search_rounded,
                  color: darkBlue,
                ),
                suffixIcon:
                    searchingDestination
                        ? const Padding(
                            padding:
                                EdgeInsets.all(
                              13,
                            ),
                            child:
                                SizedBox(
                              width: 18,
                              height: 18,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth:
                                    2,
                              ),
                            ),
                          )
                        : null,
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets
                        .symmetric(
                  vertical: 16,
                  horizontal: 4,
                ),
              ),
            ),
          ),

          if (destinations.isNotEmpty)
            _destinationResults(),

          if (selectedDestination !=
              null) ...[
            const SizedBox(height: 14),
            _selectedDestinationCard(),
          ],

          const SizedBox(height: 22),

          const Text(
            'Berat barang',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 10),

          _weightSelector(),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed:
                  calculatingShipping
                      ? null
                      : calculateShipping,
              icon: calculatingShipping
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.search_rounded,
                      size: 20,
                    ),
              label: Text(
                calculatingShipping
                    ? 'Mencari ongkir...'
                    : 'Cek ongkir',
              ),
              style:
                  ElevatedButton.styleFrom(
                backgroundColor: darkBlue,
                foregroundColor:
                    Colors.white,
                elevation: 0,
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          if (shippingOptions
              .isNotEmpty) ...[
            const SizedBox(height: 26),
            _shippingResults(),
          ],
        ],
      ),
    );
  }

  // ============================================================
  // DESTINATION RESULTS
  // ============================================================

  Widget _destinationResults() {
    return Container(
      margin:
          const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xffE7EAF0),
        ),
      ),
      child: Column(
        children: destinations.map(
          (destination) {
            return InkWell(
              borderRadius:
                  BorderRadius.circular(16),
              onTap: () {
                setState(() {
                  selectedDestination =
                      destination;

                  destinationController
                      .text = destination[
                              'label']
                          ?.toString() ??
                      '';

                  destinations = [];
                  shippingOptions = [];
                  selectedShipping = null;
                });
              },
              child: Padding(
                padding:
                    const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration:
                          BoxDecoration(
                        color:
                            const Color(0xffEEF3FF),
                        borderRadius:
                            BorderRadius
                                .circular(12),
                      ),
                      child: const Icon(
                        Icons
                            .location_on_rounded,
                        color: darkBlue,
                        size: 19,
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
                            destination[
                                        'label']
                                    ?.toString() ??
                                'Lokasi',
                            style:
                                const TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  FontWeight
                                      .w700,
                            ),
                          ),

                          const SizedBox(
                              height: 3),

                          Text(
                            '${destination['city_name'] ?? ''}, '
                            '${destination['province_name'] ?? ''}',
                            style:
                                const TextStyle(
                              fontSize: 11.5,
                              color:
                                  mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons
                          .chevron_right_rounded,
                      color:
                          Color(0xffA5AAB5),
                    ),
                  ],
                ),
              ),
            );
          },
        ).toList(),
      ),
    );
  }

  // ============================================================
  // SELECTED DESTINATION
  // ============================================================

  Widget _selectedDestinationCard() {
    return Container(
      padding:
          const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:
            const Color(0xffEEF3FF),
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color:
              const Color(0xffD7E1FF),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration:
                BoxDecoration(
              color: darkBlue,
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tujuan dipilih',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 11,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  selectedDestination?[
                              'label']
                          ?.toString() ??
                      '',
                  style:
                      const TextStyle(
                    fontSize: 13,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                selectedDestination =
                    null;
                destinationController
                    .clear();
                shippingOptions = [];
                selectedShipping = null;
              });
            },
            child: const Icon(
              Icons.close_rounded,
              color: mutedText,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WEIGHT
  // ============================================================

  Widget _weightSelector() {
    final weights = <int>[
      500,
      1000,
      2000,
      3000,
      5000,
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection:
            Axis.horizontal,
        itemCount: weights.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final weight =
              weights[index];

          final selected =
              packageWeight == weight;

          final label = weight < 1000
              ? '$weight g'
              : '${weight ~/ 1000} kg';

          return GestureDetector(
            onTap: () {
              setState(() {
                packageWeight =
                    weight;
                shippingOptions = [];
                selectedShipping =
                    null;
              });
            },
            child: AnimatedContainer(
              duration:
                  const Duration(
                milliseconds: 180,
              ),
              padding:
                  const EdgeInsets
                      .symmetric(
                horizontal: 18,
              ),
              decoration:
                  BoxDecoration(
                color: selected
                    ? darkBlue
                    : const Color(
                        0xffF7F8FC,
                      ),
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
                border: Border.all(
                  color: selected
                      ? darkBlue
                      : const Color(
                          0xffE1E5ED,
                        ),
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : const Color(
                            0xff555C6C,
                          ),
                    fontSize: 12.5,
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // SHIPPING RESULTS
  // ============================================================

  Widget _shippingResults() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pilihan pengiriman',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ),

            Text(
              '${shippingOptions.length} layanan',
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ...shippingOptions.map(
          (option) =>
              _shippingOption(option),
        ),
      ],
    );
  }

  // ============================================================
  // SHIPPING OPTION
  // ============================================================

  Widget _shippingOption(
    Map<String, dynamic> option,
  ) {
    final selected =
        selectedShipping == option;

    final courier =
        option['name']?.toString() ??
            option['code']?.toString() ??
            'Kurir';

    final service =
        option['service']?.toString() ??
            'Layanan';

    final description =
        option['description']?.toString() ??
            '';

    final cost =
        option['cost']?.toString() ??
            '0';

    final etd =
        option['etd']?.toString() ??
            '-';

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedShipping =
              option;
        });
      },
      child: AnimatedContainer(
        duration:
            const Duration(
          milliseconds: 180,
        ),
        margin:
            const EdgeInsets.only(
          bottom: 10,
        ),
        padding:
            const EdgeInsets.all(15),
        decoration:
            BoxDecoration(
          color: selected
              ? const Color(0xffEEF3FF)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(
            18,
          ),
          border: Border.all(
            color: selected
                ? darkBlue
                : const Color(
                    0xffE5E8EF,
                  ),
            width:
                selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration:
                  BoxDecoration(
                color: selected
                    ? darkBlue
                    : const Color(
                        0xffEEF3FF,
                      ),
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),
              child: Icon(
                Icons
                    .local_shipping_rounded,
                color: selected
                    ? Colors.white
                    : darkBlue,
                size: 22,
              ),
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    courier,
                    style:
                        const TextStyle(
                      fontSize: 14,
                      fontWeight:
                          FontWeight.w800,
                    ),
                  ),

                  const SizedBox(
                      height: 3),

                  Text(
                    service,
                    style:
                        const TextStyle(
                      fontSize: 12,
                      color:
                          Color(0xff6F7685),
                      fontWeight:
                          FontWeight.w600,
                    ),
                  ),

                  if (description
                      .isNotEmpty) ...[
                    const SizedBox(
                        height: 3),
                    Text(
                      description,
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 10.5,
                        color:
                            Color(0xff9499A5),
                      ),
                    ),
                  ],

                  const SizedBox(
                      height: 6),

                  Row(
                    children: [
                      const Icon(
                        Icons
                            .schedule_rounded,
                        size: 14,
                        color:
                            Color(0xff7B8190),
                      ),

                      const SizedBox(
                          width: 4),

                      Text(
                        etd == '-' ||
                                etd.isEmpty
                            ? 'Estimasi tidak tersedia'
                            : '$etd hari',
                        style:
                            const TextStyle(
                          fontSize: 11,
                          color:
                              Color(0xff7B8190),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: [
                Text(
                  'Rp ${formatRupiah(cost)}',
                  style:
                      const TextStyle(
                    color: darkBlue,
                    fontSize: 14,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),

                const SizedBox(
                    height: 8),

                AnimatedContainer(
                  duration:
                      const Duration(
                    milliseconds: 180,
                  ),
                  width: 22,
                  height: 22,
                  decoration:
                      BoxDecoration(
                    shape:
                        BoxShape.circle,
                    color: selected
                        ? darkBlue
                        : Colors
                            .transparent,
                    border: Border.all(
                      color: selected
                          ? darkBlue
                          : const Color(
                              0xffC9CDD6,
                            ),
                      width: 1.7,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons
                              .check_rounded,
                          color:
                              Colors.white,
                          size: 14,
                        )
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION CARD
  // ============================================================

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        border: Border.all(
          color:
              const Color(0xffE8EBF1),
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(
              alpha: 0.025,
            ),
            blurRadius: 18,
            offset:
                const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color:
                const Color(0xffEEF3FF),
            borderRadius:
                BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: darkBlue,
            size: 20,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w800,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: mutedText,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BOTTOM BUTTON
  // ============================================================

  Widget _bottomButton() {
    final canConfirm =
        selectedMethod != 'courier' ||
        selectedShipping != null;

    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        20,
        12,
        20,
        18,
      ),
      decoration:
          const BoxDecoration(
        color: Colors.white,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed:
                loading || !canConfirm
                    ? null
                    : saveDelivery,
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  darkBlue,
              disabledBackgroundColor:
                  const Color(
                0xffD7DBE5,
              ),
              foregroundColor:
                  Colors.white,
              elevation: 0,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  17,
                ),
              ),
            ),
            child: loading
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child:
                        CircularProgressIndicator(
                      color:
                          Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    children: [
                      const Icon(
                        Icons
                            .check_circle_outline_rounded,
                        size: 20,
                      ),
                      const SizedBox(
                          width: 8),
                      Text(
                        selectedMethod ==
                                'courier'
                            ? 'Pilih & konfirmasi'
                            : 'Konfirmasi pengiriman',
                        style:
                            const TextStyle(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FORMAT RUPIAH
  // ============================================================

  String formatRupiah(
    String value,
  ) {
    final number =
        int.tryParse(value) ?? 0;

    return number
        .toString()
        .replaceAllMapped(
          RegExp(
            r'\B(?=(\d{3})+(?!\d))',
          ),
          (match) => '.',
        );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    addressController.dispose();
    destinationController.dispose();
    super.dispose();
  }
}