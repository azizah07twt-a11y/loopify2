import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../services/app_settings.dart';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() =>
      _LocationPickerScreenState();
}

class _LocationPickerScreenState
    extends State<LocationPickerScreen> {
  final MapController mapController =
      MapController();

  LatLng? selectedLocation;

  bool isLoading = true;
  bool isConfirming = false;

  // ============================================================
  // TRANSLATION
  // ============================================================

  String tr(
    AppSettings settings,
    String key,
  ) {
    final id = <String, String>{
      'choose_location': 'Pilih Lokasi',
      'map_instruction':
          'Pilih titik lokasi barang di peta',
      'use_location': 'Gunakan Lokasi Ini',
      'my_location': 'Lokasi Saya',
      'location_permission_denied':
          'Izin lokasi ditolak.',
      'location_permission_denied_forever':
          'Izin lokasi ditolak secara permanen.',
      'location_service_disabled':
          'Layanan lokasi sedang tidak aktif.',
      'location_failed':
          'Gagal mendapatkan lokasi.',
      'location_not_found':
          'Lokasi tidak ditemukan.',
      'getting_address':
          'Mencari alamat lokasi...',
      'location_selected':
          'Lokasi berhasil dipilih.',
    };

    final en = <String, String>{
      'choose_location': 'Choose Location',
      'map_instruction':
          'Choose the item location on the map',
      'use_location': 'Use This Location',
      'my_location': 'My Location',
      'location_permission_denied':
          'Location permission was denied.',
      'location_permission_denied_forever':
          'Location permission was permanently denied.',
      'location_service_disabled':
          'Location services are disabled.',
      'location_failed':
          'Failed to get your location.',
      'location_not_found':
          'Location could not be found.',
      'getting_address':
          'Getting location address...',
      'location_selected':
          'Location selected successfully.',
    };

    if (settings.language == 'en') {
      return en[key] ?? id[key] ?? key;
    }

    return id[key] ?? en[key] ?? key;
  }

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCurrentLocation();
    });
  }

  // ============================================================
  // GET CURRENT LOCATION
  // ============================================================

  Future<void> getCurrentLocation() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;

        setState(() {
          isLoading = false;
        });

        showMessage(
          tr(
            context.read<AppSettings>(),
            'location_service_disabled',
          ),
        );

        return;
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
            await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (!mounted) return;

        setState(() {
          isLoading = false;
        });

        showMessage(
          tr(
            context.read<AppSettings>(),
            'location_permission_denied',
          ),
        );

        return;
      }

      if (permission ==
          LocationPermission.deniedForever) {
        if (!mounted) return;

        setState(() {
          isLoading = false;
        });

        showMessage(
          tr(
            context.read<AppSettings>(),
            'location_permission_denied_forever',
          ),
        );

        return;
      }

      final position =
          await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        selectedLocation = location;
        isLoading = false;
      });

      WidgetsBinding.instance
          .addPostFrameCallback((_) {
        if (!mounted) return;

        try {
          mapController.move(
            location,
            16,
          );
        } catch (_) {
          // Map belum siap. Tidak perlu melakukan apa-apa.
        }
      });
    } catch (error) {
      debugPrint(
        'LOCATION ERROR: $error',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      showMessage(
        '${tr(context.read<AppSettings>(), 'location_failed')} $error',
      );
    }
  }

  // ============================================================
  // REVERSE GEOCODING
  // ============================================================

  Future<String?> getAddressFromCoordinates(
    LatLng location,
  ) async {
    try {
      final uri = Uri.https(
        'nominatim.openstreetmap.org',
        '/reverse',
        {
          'format': 'jsonv2',
          'lat': location.latitude.toString(),
          'lon': location.longitude.toString(),
          'zoom': '18',
          'addressdetails': '1',
          'accept-language':
              context.read<AppSettings>().language ==
                      'en'
                  ? 'en'
                  : 'id',
        },
      );

      final response = await http.get(
        uri,
        headers: const {
          'Accept':
              'application/json',
        },
      );

      if (response.statusCode != 200) {
        return null;
      }

      final data =
          jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        return null;
      }

      final displayName =
          data['display_name'];

      if (displayName != null &&
          displayName.toString().trim().isNotEmpty) {
        return displayName.toString();
      }

      final address =
          data['address'];

      if (address is Map<String, dynamic>) {
        final parts = <String>[];

        final road =
            address['road']?.toString();

        final village =
            address['village']?.toString() ??
                address['suburb']?.toString() ??
                address['neighbourhood']
                    ?.toString();

        final city =
            address['city']?.toString() ??
                address['town']?.toString() ??
                address['municipality']
                    ?.toString();

        final state =
            address['state']?.toString();

        if (road != null &&
            road.isNotEmpty) {
          parts.add(road);
        }

        if (village != null &&
            village.isNotEmpty) {
          parts.add(village);
        }

        if (city != null &&
            city.isNotEmpty) {
          parts.add(city);
        }

        if (state != null &&
            state.isNotEmpty) {
          parts.add(state);
        }

        if (parts.isNotEmpty) {
          return parts.join(', ');
        }
      }
    } catch (error) {
      debugPrint(
        'REVERSE GEOCODING ERROR: $error',
      );
    }

    return null;
  }

  // ============================================================
  // CONFIRM LOCATION
  // ============================================================

  Future<void> confirmLocation() async {
    if (selectedLocation == null ||
        isConfirming) {
      return;
    }

    final settings =
        context.read<AppSettings>();

    setState(() {
      isConfirming = true;
    });

    try {
      final location =
          selectedLocation!;

      String? address =
          await getAddressFromCoordinates(
        location,
      );

      // Kalau reverse geocoding gagal,
      // tetap kirim koordinat sebagai fallback.
      address ??=
          '${location.latitude.toStringAsFixed(6)}, '
          '${location.longitude.toStringAsFixed(6)}';

      if (!mounted) return;

      Navigator.pop(
        context,
        {
          'address': address,
          'latitude': location.latitude,
          'longitude': location.longitude,
        },
      );
    } catch (error) {
      debugPrint(
        'CONFIRM LOCATION ERROR: $error',
      );

      if (!mounted) return;

      setState(() {
        isConfirming = false;
      });

      showMessage(
        tr(
          settings,
          'location_not_found',
        ),
      );
    }
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final settings =
        context.watch<AppSettings>();

    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final backgroundColor = isDark
        ? const Color(0xff101114)
        : const Color(0xffF7F7FA);

    final surfaceColor = isDark
        ? const Color(0xff1A1B20)
        : Colors.white;

    final textColor = isDark
        ? Colors.white
        : const Color(0xff20243A);

    final mutedColor = isDark
        ? const Color(0xff9DA3B0)
        : const Color(0xff9296AA);

    final borderColor = isDark
        ? const Color(0xff30323A)
        : const Color(0xffE3E4EC);

    return Scaffold(
      backgroundColor:
          backgroundColor,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor:
            backgroundColor,
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: textColor,
          ),
          onPressed:
              isConfirming
                  ? null
                  : () {
                      Navigator.pop(
                        context,
                      );
                    },
        ),

        title: Text(
          tr(
            settings,
            'choose_location',
          ),
          style: TextStyle(
            color: textColor,
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: Stack(
        children: [
          FlutterMap(
            mapController:
                mapController,

            options: MapOptions(
              initialCenter:
                  selectedLocation ??
                      const LatLng(
                        -7.983908,
                        112.621391,
                      ),
              initialZoom: 13,

              onTap: (_, point) {
                setState(() {
                  selectedLocation =
                      point;
                });
              },
            ),

            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.example.loopify',
              ),

              MarkerLayer(
                markers:
                    selectedLocation ==
                            null
                        ? []
                        : [
                            Marker(
                              point:
                                  selectedLocation!,
                              width: 50,
                              height: 50,
                              child:
                                  Icon(
                                Icons
                                    .location_pin,
                                color:
                                    const Color(
                                  0xff315BCB,
                                ),
                                size: 48,
                              ),
                            ),
                          ],
              ),
            ],
          ),

          // ======================================================
          // INSTRUCTION CARD
          // ======================================================

          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              decoration:
                  BoxDecoration(
                color: surfaceColor,
                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
                border: Border.all(
                  color: borderColor,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(
                      alpha:
                          isDark
                              ? 0.2
                              : 0.08,
                    ),
                    blurRadius: 12,
                    offset:
                        const Offset(
                      0,
                      4,
                    ),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons
                        .location_on_outlined,
                    color:
                        Color(0xff315BCB),
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(
                    child: Text(
                      tr(
                        settings,
                        'map_instruction',
                      ),
                      style: TextStyle(
                        color:
                            textColor,
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ======================================================
          // MY LOCATION BUTTON
          // ======================================================

          Positioned(
            right: 16,
            bottom: 110,
            child: FloatingActionButton(
              backgroundColor:
                  const Color(
                0xff315BCB,
              ),
              onPressed:
                  isLoading ||
                          isConfirming
                      ? null
                      : getCurrentLocation,
              child: const Icon(
                Icons
                    .my_location_rounded,
                color:
                    Colors.white,
              ),
            ),
          ),

          // ======================================================
          // CONFIRM BUTTON
          // ======================================================

          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SizedBox(
              height: 54,
              child:
                  ElevatedButton(
                onPressed:
                    selectedLocation ==
                                null ||
                            isConfirming
                        ? null
                        : confirmLocation,

                style:
                    ElevatedButton
                        .styleFrom(
                  backgroundColor:
                      const Color(
                    0xff315CCF,
                  ),
                  disabledBackgroundColor:
                      isDark
                          ? const Color(
                              0xff30323A,
                            )
                          : Colors
                              .grey
                              .shade300,
                  foregroundColor:
                      Colors.white,
                  elevation: 0,
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                      18,
                    ),
                  ),
                ),

                child:
                    isConfirming
                        ? const SizedBox(
                            width: 23,
                            height: 23,
                            child:
                                CircularProgressIndicator(
                              strokeWidth:
                                  2.5,
                              color: Colors
                                  .white,
                            ),
                          )
                        : Text(
                            tr(
                              settings,
                              'use_location',
                            ),
                            style:
                                const TextStyle(
                              fontSize:
                                  15,
                              fontWeight:
                                  FontWeight
                                      .w800,
                            ),
                          ),
              ),
            ),
          ),

          // ======================================================
          // LOADING
          // ======================================================

          if (isLoading)
            Container(
              color: isDark
                  ? const Color(
                      0x99000000,
                    )
                  : const Color(
                      0x66FFFFFF,
                    ),
              child:
                  const Center(
                child:
                    CircularProgressIndicator(
                  color:
                      Color(0xff315CCF),
                ),
              ),
            ),
        ],
      ),
    );
  }
}