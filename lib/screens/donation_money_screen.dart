import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/foundation.dart';
import 'donation_payment_screen.dart';

class DonationMoneyScreen
    extends StatefulWidget {
  final Foundation foundation;

  const DonationMoneyScreen({
    super.key,
    required this.foundation,
  });

  @override
  State<DonationMoneyScreen> createState() =>
      _DonationMoneyScreenState();
}

class _DonationMoneyScreenState
    extends State<DonationMoneyScreen> {
  final TextEditingController
      _amountController =
      TextEditingController();

  bool _loading = false;

  final SupabaseClient supabase =
      Supabase.instance.client;

  static const darkBlue =
      Color(0xff2949A8);

  static const background =
      Color(0xffF7F8FC);

  static const textDark =
      Color(0xff171A24);

  static const textMuted =
      Color(0xff6B7280);

  static const border =
      Color(0xffE7E9EF);

  final List<int> _quickAmounts = [
    10000,
    25000,
    50000,
    100000,
  ];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _setAmount(int amount) {
    _amountController.text =
        amount.toString();

    _amountController.selection =
        TextSelection.fromPosition(
      TextPosition(
        offset:
            _amountController.text.length,
      ),
    );

    setState(() {});
  }

  int get _currentAmount {
    final raw = _amountController.text
        .replaceAll(RegExp(r'[^0-9]'), '');

    return int.tryParse(raw) ?? 0;
  }

  String _formatRupiah(int amount) {
    if (amount <= 0) {
      return 'Rp0';
    }

    final number = amount.toString();
    final reversed =
        number.split('').reversed.toList();

    final groups = <String>[];

    for (var i = 0;
        i < reversed.length;
        i += 3) {
      final end =
          (i + 3 > reversed.length)
              ? reversed.length
              : i + 3;

      groups.add(
        reversed
            .sublist(i, end)
            .reversed
            .join(),
      );
    }

    return 'Rp${groups.reversed.join('.')}';
  }

  Future<void> _createPayment() async {
    final rawAmount = _amountController.text
        .replaceAll(RegExp(r'[^0-9]'), '');

    final amount = int.tryParse(rawAmount);

    if (amount == null || amount <= 0) {
      _showMessage(
        'Masukkan nominal donasi terlebih dahulu.',
      );
      return;
    }

    if (amount < 1000) {
      _showMessage(
        'Minimal donasi Rp1.000.',
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
    });

    try {
      final response =
          await supabase.functions.invoke(
        'create-midtrans-payment',
        body: {
          'foundation_id':
              widget.foundation.id,
          'amount': amount,
        },
      );

      final data = response.data;

      if (data == null ||
          data['redirect_url'] == null) {
        throw Exception(
          'URL pembayaran tidak ditemukan.',
        );
      }

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              DonationPaymentScreen(
            paymentUrl:
                data['redirect_url'],
            orderId: data['order_id'],
            donationId:
                data['donation_id'],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Gagal membuat pembayaran:\n$e',
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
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
        backgroundColor: background,
        foregroundColor: textDark,
        elevation: 0,
        scrolledUnderElevation: 0,

        leading: IconButton(
          onPressed: () =>
              Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
        ),

        title: const Text(
          'Donasi uang',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding:
                  const EdgeInsets.fromLTRB(
                20,
                8,
                20,
                30,
              ),
              children: [
                _buildFoundationHeader(),

                const SizedBox(height: 26),

                const Text(
                  'Berapa yang ingin kamu donasikan?',
                  style: TextStyle(
                    fontSize: 22,
                    height: 1.2,
                    fontWeight:
                        FontWeight.w800,
                    color: textDark,
                  ),
                ),

                const SizedBox(height: 7),

                const Text(
                  'Setiap nominal dapat membantu memenuhi kebutuhan yayasan.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: textMuted,
                  ),
                ),

                const SizedBox(height: 22),

                _buildAmountInput(),

                const SizedBox(height: 15),

                _buildQuickAmounts(),

                const SizedBox(height: 20),

                _buildSummary(),

                const SizedBox(height: 14),

                _buildPaymentInfo(),
              ],
            ),
          ),

          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildFoundationHeader() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xffEEF3FF),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            clipBehavior:
                Clip.antiAlias,
            child: widget.foundation.logoUrl
                    .isNotEmpty
                ? Image.network(
                    widget.foundation.logoUrl,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) =>
                            _defaultLogo(),
                  )
                : _defaultLogo(),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.foundation.name,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style:
                            const TextStyle(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.w800,
                          color: textDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.verified_rounded,
                      color: darkBlue,
                      size: 16,
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: textMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      widget.foundation.city,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _defaultLogo() {
    return const Center(
      child: Icon(
        Icons.volunteer_activism_outlined,
        color: darkBlue,
        size: 27,
      ),
    );
  }

  Widget _buildAmountInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        18,
        13,
        18,
        12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: _currentAmount >= 1000
              ? darkBlue
              : border,
          width:
              _currentAmount >= 1000
                  ? 1.4
                  : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'NOMINAL DONASI',
            style: TextStyle(
              fontSize: 9.5,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w800,
              color: textMuted,
            ),
          ),

          const SizedBox(height: 5),

          Row(
            crossAxisAlignment:
                CrossAxisAlignment.center,
            children: [
              const Text(
                'Rp',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                  color: textDark,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: TextField(
                  controller:
                      _amountController,
                  keyboardType:
                      TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter
                        .digitsOnly,
                  ],
                  onChanged: (_) {
                    setState(() {});
                  },
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight:
                        FontWeight.w800,
                    color: textDark,
                  ),
                  decoration:
                      const InputDecoration(
                    hintText: '50.000',
                    hintStyle: TextStyle(
                      color: Color(0xffC4C7CE),
                      fontSize: 27,
                      fontWeight:
                          FontWeight.w700,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          const Text(
            'Minimal donasi Rp1.000',
            style: TextStyle(
              fontSize: 10.5,
              color: textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAmounts() {
    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        const Text(
          'Pilih cepat',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
        ),

        const SizedBox(height: 9),

        Row(
          children:
              _quickAmounts.map(
            (amount) {
              final selected =
                  _currentAmount == amount;

              return Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.only(
                    right: 7,
                  ),
                  child: Material(
                    color: selected
                        ? darkBlue
                        : Colors.white,
                    borderRadius:
                        BorderRadius.circular(11),
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(
                        11,
                      ),
                      onTap: () =>
                          _setAmount(amount),
                      child: Container(
                        height: 40,
                        alignment:
                            Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius
                                  .circular(11),
                          border: Border.all(
                            color: selected
                                ? darkBlue
                                : border,
                          ),
                        ),
                        child: Text(
                          _shortRupiah(amount),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                FontWeight.w700,
                            color: selected
                                ? Colors.white
                                : textDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ).toList(),
        ),
      ],
    );
  }

  String _shortRupiah(int amount) {
    if (amount >= 1000000) {
      return 'Rp${amount ~/ 1000000}jt';
    }

    if (amount >= 1000) {
      return 'Rp${amount ~/ 1000}k';
    }

    return 'Rp$amount';
  }

  Widget _buildSummary() {
    final amount = _currentAmount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        border: Border.all(
          color: border,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Ringkasan donasi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),

              const Spacer(),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color:
                      const Color(0xffEAF0FF),
                  borderRadius:
                      BorderRadius.circular(7),
                ),
                child: const Text(
                  'AMOUNT',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 8,
                    fontWeight:
                        FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _summaryRow(
            'Donasi',
            _formatRupiah(amount),
          ),

          const SizedBox(height: 9),

          _summaryRow(
            'Biaya layanan',
            'Rp0',
          ),

          const Padding(
            padding: EdgeInsets.symmetric(
              vertical: 12,
            ),
            child: Divider(
              height: 1,
              color: border,
            ),
          ),

          _summaryRow(
            'Total',
            _formatRupiah(amount),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String title,
    String value, {
    bool bold = false,
  }) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: bold ? 12.5 : 11.5,
            fontWeight:
                bold
                    ? FontWeight.w800
                    : FontWeight.w500,
            color:
                bold ? textDark : textMuted,
          ),
        ),

        const Spacer(),

        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 14 : 11.5,
            fontWeight:
                bold
                    ? FontWeight.w800
                    : FontWeight.w600,
            color:
                bold ? darkBlue : textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentInfo() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xffEEF3FF),
        borderRadius:
            BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: darkBlue,
              size: 19,
            ),
          ),

          const SizedBox(width: 11),

          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Pembayaran aman',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        FontWeight.w800,
                    color: textDark,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Pembayaran akan diproses melalui payment gateway Midtrans.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    final enabled =
        _currentAmount >= 1000 &&
        !_loading;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          20,
          12,
          20,
          12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: border,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.05,
              ),
              blurRadius: 14,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed:
                enabled ? _createPayment : null,
            style:
                ElevatedButton.styleFrom(
              backgroundColor: darkBlue,
              disabledBackgroundColor:
                  const Color(0xffD5D9E2),
              foregroundColor:
                  Colors.white,
              disabledForegroundColor:
                  Colors.white,
              elevation: 0,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(15),
              ),
            ),
            child: _loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2.3,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        enabled
                            ? 'Lanjutkan ke Pembayaran'
                            : 'Masukkan Nominal Donasi',
                        style:
                            const TextStyle(
                          fontSize: 13.5,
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
}