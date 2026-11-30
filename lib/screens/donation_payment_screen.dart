import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DonationPaymentScreen
    extends StatefulWidget {
  final String paymentUrl;
  final String orderId;
  final String donationId;

  const DonationPaymentScreen({
    super.key,
    required this.paymentUrl,
    required this.orderId,
    required this.donationId,
  });

  @override
  State<DonationPaymentScreen> createState() =>
      _DonationPaymentScreenState();
}

class _DonationPaymentScreenState
    extends State<DonationPaymentScreen> {
  late final WebViewController _controller;

  int _progress = 0;
  bool _hasError = false;

  static const darkBlue =
      Color(0xff2949A8);

  static const textDark =
      Color(0xff171A24);

  static const background =
      Color(0xffF7F8FC);

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(
        JavaScriptMode.unrestricted,
      )
      ..setBackgroundColor(
        background,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;

            setState(() {
              _progress = progress;
            });
          },

          onPageStarted: (_) {
            if (!mounted) return;

            setState(() {
              _hasError = false;
            });
          },

          onPageFinished: (_) {
            if (!mounted) return;

            setState(() {
              _progress = 100;
            });
          },

          onWebResourceError: (error) {
            debugPrint(
              'WEBVIEW ERROR: ${error.description}',
            );

            if (!mounted) return;

            setState(() {
              _hasError = true;
            });
          },

          onNavigationRequest:
              (request) async {
            final uri =
                Uri.tryParse(request.url);

            if (uri == null) {
              return NavigationDecision.prevent;
            }

            final scheme =
                uri.scheme.toLowerCase();

            if (scheme == 'http' ||
                scheme == 'https') {
              return NavigationDecision.navigate;
            }

            try {
              final launched =
                  await launchUrl(
                uri,
                mode: LaunchMode
                    .externalApplication,
              );

              if (!launched && mounted) {
                _showMessage(
                  'Tidak dapat membuka aplikasi pembayaran.',
                );
              }
            } catch (e) {
              debugPrint(
                'External URL error: $e',
              );

              if (mounted) {
                _showMessage(
                  'Gagal membuka aplikasi pembayaran.',
                );
              }
            }

            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(widget.paymentUrl),
      );
  }

  Future<void> _reload() async {
    setState(() {
      _hasError = false;
      _progress = 0;
    });

    await _controller.reload();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior:
              SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: textDark,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          onPressed: () =>
              Navigator.pop(context),
          icon: const Icon(
            Icons.close_rounded,
            size: 23,
          ),
        ),

        titleSpacing: 0,

        title: const Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Text(
              'Pembayaran',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 1),
            Text(
              'Diproses secara aman',
              style: TextStyle(
                fontSize: 10.5,
                color: Color(0xff7B8190),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(
              Icons.refresh_rounded,
              size: 21,
            ),
          ),
          const SizedBox(width: 5),
        ],

        bottom: PreferredSize(
          preferredSize:
              const Size.fromHeight(2),
          child: _progress < 100
              ? LinearProgressIndicator(
                  value: _progress / 100,
                  minHeight: 2,
                  backgroundColor:
                      Colors.transparent,
                  color: darkBlue,
                )
              : const SizedBox(
                  height: 2,
                ),
        ),
      ),

      body: Stack(
        children: [
          if (!_hasError)
            WebViewWidget(
              controller: _controller,
            )
          else
            _buildErrorState(),

          if (_progress < 100 &&
              !_hasError)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 3,
                color: Colors.transparent,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xffEAF0FF),
                borderRadius:
                    BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: darkBlue,
                size: 36,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Halaman pembayaran gagal dimuat',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Periksa koneksi internet kamu lalu coba muat ulang halaman pembayaran.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: Color(0xff6B7280),
              ),
            ),

            const SizedBox(height: 22),

            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _reload,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 19,
                ),
                label: const Text(
                  'Coba lagi',
                  style: TextStyle(
                    fontWeight:
                        FontWeight.w700,
                  ),
                ),
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor: darkBlue,
                  foregroundColor:
                      Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(13),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}