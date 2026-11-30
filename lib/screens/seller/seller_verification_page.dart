
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/seller_verification_service.dart';

class SellerVerificationPage extends StatefulWidget {
  const SellerVerificationPage({super.key});

  @override
  State<SellerVerificationPage> createState() =>
      _SellerVerificationPageState();
}

class _SellerVerificationPageState
    extends State<SellerVerificationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _idController = TextEditingController();

  final _service = SellerVerificationService();
  final _picker = ImagePicker();

  static const Color primary = Color(0xff20234F);
  static const Color background = Color(0xffF5F6FA);

  Uint8List? _documentBytes;
  String? _documentExtension;
  bool _loading = false;

  Future<void> _pickDocument() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked != null) {
        final bytes = await picked.readAsBytes();

        if (!mounted) return;

        setState(() {
          _documentBytes = bytes;
          _documentExtension = picked.name.contains('.')
              ? picked.name.split('.').last.toLowerCase()
              : 'jpg';
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_documentBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih dokumen terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      await _service.submitVerification(
        fullName: _nameController.text.trim(),
        idNumber: _idController.text.trim(),
        documentBytes: _documentBytes!,
        fileExtension: _documentExtension ?? 'jpg',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengajuan verifikasi berhasil dikirim.'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim pengajuan: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      hintStyle: const TextStyle(
        color: Color(0xffA0A3B5),
        fontSize: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xffE8E9F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xffE8E9F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget _sectionTitle(String title, String number) {
    return Row(
      children: [
        Container(
          width: 25,
          height: 25,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.09),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xff20213A),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: primary,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Verifikasi Penjual',
          style: TextStyle(
            color: primary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xffECECF2),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lengkapi Data Penjual',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xff20213A),
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Isi informasi berikut untuk mengajukan verifikasi akun penjual.',
                style: TextStyle(
                  color: Color(0xff898C9D),
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 27),

              _sectionTitle('Informasi Pribadi', '01'),
              const SizedBox(height: 17),

              const Text(
                'Nama lengkap',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff55576B),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration('Masukkan nama lengkap'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
              ),

              const SizedBox(height: 18),

              const Text(
                'Nomor identitas',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xff55576B),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _idController,
                keyboardType: TextInputType.number,
                decoration: _inputDecoration('Masukkan nomor identitas'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nomor identitas wajib diisi.'
                        : null,
              ),

              const SizedBox(height: 27),

              _sectionTitle('Dokumen Identitas', '02'),
              const SizedBox(height: 8),
              const Text(
                'Unggah foto dokumen identitas untuk keperluan verifikasi.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xff898C9D),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 15),

              GestureDetector(
                onTap: _loading ? null : _pickDocument,
                child: Container(
                  width: double.infinity,
                  height: 210,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _documentBytes == null
                          ? const Color(0xffDCDDEA)
                          : primary.withOpacity(0.35),
                      width: 1.2,
                    ),
                  ),
                  child: _documentBytes == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: primary.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                'Foto',
                                style: TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              'Pilih dokumen identitas',
                              style: TextStyle(
                                color: Color(0xff20213A),
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Ketuk untuk mengambil gambar dari galeri',
                              style: TextStyle(
                                color: Color(0xff9699A9),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Pilih Foto',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Image.memory(
                            _documentBytes!,
                            width: double.infinity,
                            height: 210,
                            fit: BoxFit.contain,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 13),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xffECEEF8),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Text(
                  'Pastikan dokumen merupakan milik sendiri dan foto terlihat jelas. Untuk pengujian aplikasi, gunakan gambar dummy, bukan KTP asli.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xff62657B),
                    height: 1.7,
                  ),
                ),
              ),

              const SizedBox(height: 27),

              SizedBox(
                width: double.infinity,
                height: 53,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    disabledBackgroundColor: primary.withOpacity(0.5),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: primary.withOpacity(0.25),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Kirim Pengajuan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 15),

              const Center(
                child: Text(
                  'Pengajuan akan diperiksa oleh admin Loopify.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xffA0A2B0),
                    fontSize: 10,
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
