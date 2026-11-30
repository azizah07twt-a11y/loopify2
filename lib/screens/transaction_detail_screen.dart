import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/product.dart';
import '../services/app_settings.dart';

const Color appPrimary = Color(0xFF3158C2);
const Color appPrimaryDark = Color(0xFF20234F);
const Color appSoftBlue = Color(0xFFEFF4FF);
const Color appMuted = Color(0xFF7A8293);
const Color appBorder = Color(0xFFE5E7EB);
const Color appGreen = Color(0xFF18A866);



String checkoutText(
  AppSettings settings,
  String key,
) {
  final id = <String, String>{
    'checkout': 'Checkout',
    'order': 'Pesanan',
    'payment': 'Pembayaran',
    'product': 'PRODUK',
    'seller': 'Penjual',
    'payment_summary': 'Ringkasan pembayaran',
    'check_order_details':
        'Pastikan detail pesanan kamu sudah benar.',
    'item_price': 'Harga barang',
    'service_fee': 'Biaya layanan',
    'total_payment': 'Total pembayaran',
    'all_fees_included': 'Termasuk semua biaya',
    'payment_method': 'Metode pembayaran',
    'payment_midtrans':
        'Pembayaran aman diproses melalui Midtrans.',
    'secure_payment':
        'Pembayaran aman dan terpercaya',
    'bank': 'Bank',
    'ewallet': 'E-Wallet',
    'qris': 'QRIS',
    'card': 'Kartu',
    'midtrans_redirect_info':
        'Setelah menekan Bayar Sekarang, kamu akan diarahkan ke halaman pembayaran Midtrans.',
    'secure_payment_title': 'Pembayaran aman',
    'secure_payment_description':
        'Informasi pembayaran diproses melalui sistem Midtrans.',
    'total_paid': 'Total yang dibayar',
    'pay_now': 'Bayar Sekarang',
    'preparing_payment': 'Menyiapkan pembayaran...',
    'midtrans_payment': 'Pembayaran Midtrans',
    'safe': 'Aman',
    'payment_opened':
        'Halaman pembayaran Midtrans dibuka di tab baru.',
    'login_required':
        'Silakan login terlebih dahulu.',
    'product_id_missing':
        'ID produk tidak ditemukan.',
    'product_name_missing':
        'Nama produk tidak ditemukan.',
    'invalid_price':
        'Harga produk tidak valid.',
    'payment_failed':
        'Gagal membuat pembayaran Midtrans.',
    'payment_url_missing':
        'URL pembayaran Midtrans tidak ditemukan.',
    'invalid_payment_url':
        'URL pembayaran Midtrans tidak valid.',
    'browser_failed':
        'Browser tidak dapat membuka halaman Midtrans.',
  };

  final en = <String, String>{
    'checkout': 'Checkout',
    'order': 'Order',
    'payment': 'Payment',
    'product': 'PRODUCT',
    'seller': 'Seller',
    'payment_summary': 'Payment summary',
    'check_order_details':
        'Make sure your order details are correct.',
    'item_price': 'Item price',
    'service_fee': 'Service fee',
    'total_payment': 'Total payment',
    'all_fees_included': 'All fees included',
    'payment_method': 'Payment method',
    'payment_midtrans':
        'Payments are securely processed through Midtrans.',
    'secure_payment':
        'Secure and trusted payment',
    'bank': 'Bank',
    'ewallet': 'E-Wallet',
    'qris': 'QRIS',
    'card': 'Card',
    'midtrans_redirect_info':
        'After tapping Pay Now, you will be redirected to the Midtrans payment page.',
    'secure_payment_title': 'Secure payment',
    'secure_payment_description':
        'Payment information is processed through the Midtrans system.',
    'total_paid': 'Total paid',
    'pay_now': 'Pay Now',
    'preparing_payment': 'Preparing payment...',
    'midtrans_payment': 'Midtrans Payment',
    'safe': 'Safe',
    'payment_opened':
        'The Midtrans payment page was opened in a new tab.',
    'login_required':
        'Please log in first.',
    'product_id_missing':
        'Product ID not found.',
    'product_name_missing':
        'Product name not found.',
    'invalid_price':
        'Invalid product price.',
    'payment_failed':
        'Failed to create Midtrans payment.',
    'payment_url_missing':
        'Midtrans payment URL was not found.',
    'invalid_payment_url':
        'Invalid Midtrans payment URL.',
    'browser_failed':
        'The browser could not open the Midtrans page.',
  };

  return (settings.language == 'en' ? en : id)[key] ?? key;
}

// ============================================================
// THEME HELPERS
// ============================================================

bool checkoutIsDark(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

Color checkoutBackground(BuildContext context) {
  return checkoutIsDark(context)
      ? const Color(0xFF101114)
      : const Color(0xFFF6F8FC);
}

Color checkoutSurface(BuildContext context) {
  return checkoutIsDark(context)
      ? const Color(0xFF1A1B20)
      : Colors.white;
}

Color checkoutTextColor(BuildContext context) {
  return checkoutIsDark(context)
      ? Colors.white
      : appPrimaryDark;
}

Color checkoutMuted(BuildContext context) {
  return checkoutIsDark(context)
      ? const Color(0xFF9DA3B0)
      : appMuted;
}

Color checkoutBorder(BuildContext context) {
  return checkoutIsDark(context)
      ? const Color(0xFF30323A)
      : appBorder;
}

Color checkoutSoftBlue(BuildContext context) {
  return checkoutIsDark(context)
      ? const Color(0xFF202D50)
      : appSoftBlue;
}

// ============================================================
// TRANSACTION DETAIL SCREEN
// ============================================================

class TransactionDetailScreen extends StatefulWidget {
  final Product product;

  const TransactionDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState
    extends State<TransactionDetailScreen> {
  bool isLoading = false;

  final SupabaseClient supabase =
      Supabase.instance.client;

  // ==========================================================
  // FORMAT PRICE
  // ==========================================================

  String formatPrice(num price) {
    final value = price.toInt().toString();

    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      if (i > 0 &&
          (value.length - i) % 3 == 0) {
        buffer.write('.');
      }

      buffer.write(value[i]);
    }

    return 'Rp${buffer.toString()}';
  }

  // ==========================================================
  // CREATE MIDTRANS PAYMENT
  // ==========================================================

  Future<void> payNow() async {
    final settings = context.read<AppSettings>();
    final user = supabase.auth.currentUser;

    // --------------------------------------------------------
    // USER CHECK
    // --------------------------------------------------------

    if (user == null) {
      _showMessage(
        checkoutText(
          settings,
          'login_required',
        ),
      );
      return;
    }

    // --------------------------------------------------------
    // PRODUCT VALIDATION
    // --------------------------------------------------------

    if (widget.product.id.isEmpty) {
      _showMessage(
        checkoutText(
          settings,
          'product_id_missing',
        ),
      );
      return;
    }

    if (widget.product.name.trim().isEmpty) {
      _showMessage(
        checkoutText(
          settings,
          'product_name_missing',
        ),
      );
      return;
    }

    final productPrice =
        widget.product.price.toInt();

    if (productPrice < 1000) {
      _showMessage(
        checkoutText(
          settings,
          'invalid_price',
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // ======================================================
      // ORDER ID
      // ======================================================

      final orderId =
          'LOOPIFY-${DateTime.now().millisecondsSinceEpoch}';

      debugPrint(
        '========================================',
      );

      debugPrint(
        'LOOPIFY MIDTRANS PRODUCT PAYMENT',
      );

      debugPrint(
        'payment_type: product',
      );

      debugPrint(
        'product_id: ${widget.product.id}',
      );

      debugPrint(
        'product_name: ${widget.product.name}',
      );

      debugPrint(
        'buyer_id: ${user.id}',
      );

      debugPrint(
        'amount: $productPrice',
      );

      debugPrint(
        'order_id: $orderId',
      );

      debugPrint(
        '========================================',
      );

      // ======================================================
      // INVOKE EDGE FUNCTION
      // ======================================================

      final response =
          await supabase.functions.invoke(
        'create-midtrans-payment',
        body: {
          // Produk, bukan donasi.
          'payment_type': 'product',

          // Order ID.
          'order_id': orderId,

          // Harga produk.
          'amount': productPrice,

          // ID produk.
          //
          // Backend akan mengambil seller_id dan
          // harga asli dari tabel products berdasarkan
          // product_id ini.
          'product_id': widget.product.id,

          // Nama produk.
          'product_name': widget.product.name,

          // ID pembeli.
          'buyer_id': user.id,
        },
      );

      debugPrint(
        'MIDTRANS RESPONSE: ${response.data}',
      );

      // ======================================================
      // RESPONSE CHECK
      // ======================================================

      final data = response.data;

      if (data == null) {
        throw Exception(
          'Response pembayaran kosong.',
        );
      }

      if (data is! Map) {
        throw Exception(
          'Format response pembayaran tidak valid.',
        );
      }

      // ------------------------------------------------------
      // ERROR DARI EDGE FUNCTION
      // ------------------------------------------------------

      if (data['error'] != null) {
        throw Exception(
          data['error'].toString(),
        );
      }

      // ------------------------------------------------------
      // AMBIL PAYMENT URL
      // ------------------------------------------------------

      final paymentUrl =
          data['payment_url']?.toString() ??
          data['redirect_url']?.toString();

      if (paymentUrl == null ||
          paymentUrl.trim().isEmpty) {
        throw Exception(
          checkoutText(
            settings,
            'payment_url_missing',
          ),
        );
      }

      // ------------------------------------------------------
      // VALIDATE URL
      // ------------------------------------------------------

      final uri = Uri.tryParse(paymentUrl);

      if (uri == null ||
          (uri.scheme != 'http' &&
              uri.scheme != 'https')) {
        throw Exception(
          checkoutText(
            settings,
            'invalid_payment_url',
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      // ======================================================
      // OPEN MIDTRANS BASED ON PLATFORM
      // ======================================================

      if (kIsWeb) {
        final launched = await launchUrl(
          uri,
          webOnlyWindowName: '_self',
        );

        if (!launched) {
          throw Exception(
            checkoutText(
              settings,
              'browser_failed',
            ),
          );
        }

        return;
      }

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MidtransPaymentScreen(
            paymentUrl: uri.toString(),
          ),
        ),
      );
    } on FunctionsHttpException catch (e) {
      // ======================================================
      // SUPABASE FUNCTION ERROR
      // ======================================================

      debugPrint(
        'FUNCTION HTTP ERROR:',
      );

      debugPrint(
        'status: ${e.status}',
      );

      debugPrint(
        'details: ${e.details}',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage(
        '${checkoutText(settings, 'payment_failed')}\n'
        '${e.details ?? e.toString()}',
      );
    } catch (e) {
      // ======================================================
      // GENERAL ERROR
      // ======================================================

      debugPrint(
        'MIDTRANS ERROR: $e',
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showMessage(
        '${checkoutText(settings, 'payment_failed')}\n$e',
      );
    }
  }

  // ==========================================================
  // MESSAGE
  // ==========================================================

  void _showMessage(
    String message,
  ) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior:
              SnackBarBehavior.floating,
        ),
      );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    final settings =
        context.watch<AppSettings>();

    final productPrice =
        widget.product.price.toDouble();

    // Sementara 0 supaya harga UI sama dengan
    // harga yang digunakan Edge Function.
    final serviceFee = 0.0;

    final total =
        productPrice + serviceFee;

    return Scaffold(
      backgroundColor:
          checkoutIsDark(context)
              ? checkoutBackground(context)
              : Colors.white,

      appBar: AppBar(
        backgroundColor:
            checkoutBackground(context),
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            if (!isLoading) {
              Navigator.pop(context);
            }
          },

          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color:
                checkoutTextColor(context),
            size: 19,
          ),
        ),

        title: Text(
          checkoutText(
            settings,
            'checkout',
          ),
          style: TextStyle(
            color:
                checkoutTextColor(context),
            fontSize: 18,
            fontWeight:
                FontWeight.w800,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child:
                  SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  24,
                ),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    _buildStepper(
                      context,
                      settings,
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    _buildProductCard(
                      context,
                      settings,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    _buildSectionTitle(
                      context,
                      settings,
                      icon: Icons
                          .receipt_long_rounded,
                      title:
                          checkoutText(
                        settings,
                        'payment_summary',
                      ),
                      subtitle:
                          checkoutText(
                        settings,
                        'check_order_details',
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    _buildPaymentSummary(
                      context,
                      settings,
                      productPrice,
                      serviceFee,
                      total,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    _buildSectionTitle(
                      context,
                      settings,
                      icon: Icons
                          .account_balance_wallet_outlined,
                      title:
                          checkoutText(
                        settings,
                        'payment_method',
                      ),
                      subtitle:
                          checkoutText(
                        settings,
                        'payment_midtrans',
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    _buildPaymentMethods(
                      context,
                      settings,
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    _buildSecurityCard(
                      context,
                      settings,
                    ),
                  ],
                ),
              ),
            ),

            _buildBottomPaymentBar(
              context,
              settings,
              total,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // STEPPER
  // ==========================================================


  Widget _buildStepper(
    BuildContext context,
    AppSettings settings,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _step(
            context,
            number: '1',
            title: checkoutText(settings, 'order'),
            active: true,
          ),
          Expanded(
            child: Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: checkoutBorder(context),
            ),
          ),
          _step(
            context,
            number: '2',
            title: checkoutText(settings, 'payment'),
            active: false,
          ),
        ],
      ),
    );
  }

  Widget _step(
    BuildContext context, {
    required String number,
    required String title,
    required bool active,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? appPrimary : checkoutSoftBlue(context),
          ),
          child: Text(
            number,
            style: TextStyle(
              color: active ? Colors.white : checkoutMuted(context),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 7),
        Text(
          title,
          style: TextStyle(
            color: active ? checkoutTextColor(context) : checkoutMuted(context),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

    // ==========================================================
  // PRODUCT CARD
  // ==========================================================


  Widget _buildProductCard(
    BuildContext context,
    AppSettings settings,
  ) {
    final image = widget.product.imageUrl;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 82,
              height: 82,
              child: image.isNotEmpty
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: checkoutSoftBlue(context),
                        child: Icon(
                          Icons.image_outlined,
                          color: checkoutMuted(context),
                        ),
                      ),
                    )
                  : Container(
                      color: checkoutSoftBlue(context),
                      child: Icon(
                        Icons.image_outlined,
                        color: checkoutMuted(context),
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
                  widget.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: checkoutIsDark(context)
                        ? Colors.white
                        : const Color(0xFF202124),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatPrice(widget.product.price),
                  style: const TextStyle(
                    color: appPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.product.sellerName.isNotEmpty
                      ? widget.product.sellerName
                      : checkoutText(settings, 'seller'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: checkoutMuted(context),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

    // ==========================================================
  // SECTION TITLE
  // ==========================================================


  Widget _buildSectionTitle(
    BuildContext context,
    AppSettings settings, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: checkoutTextColor(context),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: TextStyle(
            color: checkoutMuted(context),
            fontSize: 11,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PAYMENT SUMMARY
  // ==========================================================


  Widget _buildPaymentSummary(
    BuildContext context,
    AppSettings settings,
    double productPrice,
    double serviceFee,
    double total,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: checkoutBorder(context)),
          bottom: BorderSide(color: checkoutBorder(context)),
        ),
      ),
      child: Column(
        children: [
          _priceRow(
            context,
            checkoutText(settings, 'item_price'),
            formatPrice(productPrice),
          ),
          if (serviceFee > 0) ...[
            const SizedBox(height: 12),
            _priceRow(
              context,
              checkoutText(settings, 'service_fee'),
              formatPrice(serviceFee),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                checkoutText(settings, 'total_payment'),
                style: TextStyle(
                  color: checkoutTextColor(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                formatPrice(total),
                style: const TextStyle(
                  color: appPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              checkoutText(settings, 'all_fees_included'),
              style: TextStyle(
                color: checkoutMuted(context),
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

    Widget _priceRow(
    BuildContext context,
    String title,
    String price,
  ) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment.spaceBetween,

      children: [
        Text(
          title,
          style: TextStyle(
            color:
                checkoutMuted(context),
            fontSize: 12,
          ),
        ),

        Text(
          price,
          style: TextStyle(
            color:
                checkoutTextColor(context),
            fontSize: 13,
            fontWeight:
                FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // PAYMENT METHODS
  // ==========================================================


  Widget _buildPaymentMethods(
    BuildContext context,
    AppSettings settings,
  ) {
    final methods = [
      checkoutText(settings, 'bank'),
      checkoutText(settings, 'ewallet'),
      checkoutText(settings, 'qris'),
      checkoutText(settings, 'card'),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: checkoutBorder(context)),
          bottom: BorderSide(color: checkoutBorder(context)),
        ),
      ),
      child: Wrap(
        spacing: 0,
        runSpacing: 8,
        children: [
          for (int i = 0; i < methods.length; i++) ...[
            Text(
              methods[i],
              style: TextStyle(
                color: checkoutTextColor(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (i != methods.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '•',
                  style: TextStyle(
                    color: checkoutMuted(context),
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ==========================================================
  // SECURITY
  // ==========================================================


  Widget _buildSecurityCard(
    BuildContext context,
    AppSettings settings,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            checkoutText(settings, 'secure_payment_title'),
            style: TextStyle(
              color: checkoutTextColor(context),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            checkoutText(settings, 'secure_payment_description'),
            style: TextStyle(
              color: checkoutMuted(context),
              fontSize: 10,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BOTTOM PAYMENT BAR
  // ==========================================================

  Widget _buildBottomPaymentBar(
    BuildContext context,
    AppSettings settings,
    double total,
  ) {
    return Container(
      padding:
          const EdgeInsets.fromLTRB(
        18,
        13,
        18,
        16,
      ),

      decoration:
          BoxDecoration(
        color:
            checkoutSurface(context),

        border: Border(
          top: BorderSide(
            color:
                checkoutBorder(context),
          ),
        ),
      ),

      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              mainAxisSize:
                  MainAxisSize.min,

              children: [
                Text(
                  checkoutText(
                    settings,
                    'total_paid',
                  ),
                  style: TextStyle(
                    color:
                        checkoutMuted(context),
                    fontSize: 10,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  formatPrice(total),
                  style: TextStyle(
                    color:
                        checkoutTextColor(
                      context,
                    ),
                    fontSize: 17,
                    fontWeight:
                        FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            width: 15,
          ),

          SizedBox(
            height: 52,

            child: ElevatedButton(
              onPressed:
                  isLoading
                      ? null
                      : payNow,

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    appPrimaryDark,
                foregroundColor:
                    Colors.white,
                disabledBackgroundColor:
                    appPrimaryDark.withOpacity(
                  .55,
                ),
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15),
                ),
              ),

              child: isLoading
                  ? Row(
                      mainAxisSize:
                          MainAxisSize.min,

                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color:
                                Colors.white,
                          ),
                        ),

                        const SizedBox(
                          width: 9,
                        ),

                        Text(
                          checkoutText(
                            settings,
                            'preparing_payment',
                          ),
                          style:
                              const TextStyle(
                            fontSize: 11,
                            fontWeight:
                                FontWeight.w700,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      checkoutText(
                        settings,
                        'pay_now',
                      ),
                      style:
                          const TextStyle(
                        fontSize: 13,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// MIDTRANS PAYMENT SCREEN
// ============================================================
//
// Flutter Web / Chrome:
//
// Tidak menggunakan WebViewController.
// Midtrans dibuka melalui browser/tab baru.
//
// ============================================================

class MidtransPaymentScreen extends StatefulWidget {
  final String paymentUrl;

  const MidtransPaymentScreen({
    super.key,
    required this.paymentUrl,
  });

  @override
  State<MidtransPaymentScreen> createState() =>
      _MidtransPaymentScreenState();
}

class _MidtransPaymentScreenState
    extends State<MidtransPaymentScreen> {
  late final WebViewController controller;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              isLoading = true;
              errorMessage = null;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              isLoading = false;
            });
          },
          onWebResourceError: (error) {
            if (!mounted) return;
            setState(() {
              isLoading = false;
              errorMessage = error.description;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  Future<bool> handleBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await handleBack();
        if (shouldPop && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: checkoutBackground(context),
        appBar: AppBar(
          backgroundColor: checkoutBackground(context),
          foregroundColor: checkoutTextColor(context),
          elevation: 0,
          centerTitle: true,
          title: Text(
            checkoutText(settings, 'midtrans_payment'),
            style: TextStyle(
              color: checkoutTextColor(context),
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          leading: IconButton(
            onPressed: () async {
              final shouldPop = await handleBack();
              if (shouldPop && context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: controller),
            if (isLoading)
              const Align(
                alignment: Alignment.topCenter,
                child: LinearProgressIndicator(
                  color: appPrimary,
                  minHeight: 2,
                ),
              ),
            if (errorMessage != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Halaman pembayaran gagal dimuat.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: checkoutTextColor(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: checkoutMuted(context),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            errorMessage = null;
                            isLoading = true;
                          });
                          controller.reload();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: appPrimaryDark,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
