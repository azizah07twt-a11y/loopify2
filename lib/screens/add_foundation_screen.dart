import 'package:flutter/material.dart';
import '../services/foundation_service.dart';

class AddFoundationScreen extends StatefulWidget {
  const AddFoundationScreen({super.key});

  @override
  State<AddFoundationScreen> createState() =>
      _AddFoundationScreenState();
}

class _AddFoundationScreenState
    extends State<AddFoundationScreen> {
  static const Color primary = Color(0xFF3158C2);
  static const Color background = Color(0xFFF7F8FC);
  static const Color textDark = Color(0xFF202944);
  static const Color textMuted = Color(0xFF858DA1);
  static const Color borderColor = Color(0xFFE2E6EF);
  static const Color inputColor = Color(0xFFFAFBFD);
  static const Color softBlue = Color(0xFFEDF1FF);

  final FoundationService _service = FoundationService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final ahuController = TextEditingController();
  final descriptionController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final websiteController = TextEditingController();

  bool isSubmitting = false;

  @override
  void dispose() {
    nameController.dispose();
    ahuController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    cityController.dispose();
    phoneController.dispose();
    emailController.dispose();
    websiteController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      await _service.submitFoundation(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        address: addressController.text.trim(),
        city: cityController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
        website: websiteController.text.trim(),
        ahuNumber: ahuController.text.trim(),
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: const Text(
              'Pengajuan terkirim',
              style: TextStyle(
                color: textDark,
                fontWeight: FontWeight.w800,
                fontSize: 21,
              ),
            ),
            content: const Text(
              'Data yayasan berhasil dikirim. '
              'Admin Loopify akan memeriksa data '
              'sebelum yayasan ditampilkan kepada pengguna.',
              style: TextStyle(
                color: textMuted,
                height: 1.6,
                fontSize: 14,
              ),
            ),
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(110, 46),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Mengerti'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim pengajuan: $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFB93838),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              20,
              14,
              20,
              36,
            ),
            children: [
              _buildHeader(),

              const SizedBox(height: 30),

              const Text(
                'Ajukan Yayasan',
                style: TextStyle(
                  color: textDark,
                  fontSize: 29,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),

              const SizedBox(height: 9),

              const Text(
                'Bergabung dengan ekosistem Loopify '
                'dan terima lebih banyak dukungan.',
                style: TextStyle(
                  color: textMuted,
                  fontSize: 14,
                  height: 1.7,
                ),
              ),

              const SizedBox(height: 25),

              _buildVerificationNotice(),

              const SizedBox(height: 26),

              _buildSection(
                title: 'Informasi Dasar',
                subtitle: 'Masukkan informasi resmi yayasan.',
                children: [
                  _buildField(
                    controller: nameController,
                    hint: 'Nama Yayasan',
                    required: true,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: ahuController,
                    hint: 'Nomor AHU',
                    required: true,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildSection(
                title: 'Tentang Yayasan',
                subtitle:
                    'Ceritakan kegiatan, tujuan, dan fokus yayasan.',
                children: [
                  _buildField(
                    controller: descriptionController,
                    hint: 'Deskripsi yayasan',
                    maxLines: 5,
                    maxLength: 500,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildSection(
                title: 'Lokasi',
                subtitle: 'Di mana yayasan ini berada?',
                children: [
                  _buildField(
                    controller: addressController,
                    hint: 'Alamat lengkap',
                    maxLines: 2,
                    required: true,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: cityController,
                    hint: 'Kota / Kabupaten',
                    required: true,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildSection(
                title: 'Kontak Resmi',
                subtitle:
                    'Informasi agar admin dapat menghubungi yayasan.',
                children: [
                  _buildField(
                    controller: phoneController,
                    hint: 'Nomor WhatsApp',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: emailController,
                    hint: 'Email resmi',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final email = value?.trim() ?? '';

                      if (email.isNotEmpty &&
                          !RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(email)) {
                        return 'Masukkan alamat email yang valid';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: websiteController,
                    hint: 'Website (opsional)',
                    keyboardType: TextInputType.url,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: softBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Setelah dikirim, pengajuan akan diperiksa '
                  'oleh admin. Yayasan belum ditampilkan '
                  'kepada pengguna sebelum proses verifikasi selesai.',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 12,
                    height: 1.7,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFFB9C5E6),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Ajukan Yayasan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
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

  Widget _buildHeader() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: () => Navigator.pop(context),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: borderColor),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: textDark,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationNotice() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: softBlue,
        borderRadius: BorderRadius.circular(23),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Verifikasi diperlukan',
            style: TextStyle(
              color: textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Pastikan seluruh data sesuai dengan dokumen '
            'resmi yayasan. Pengajuan akan diperiksa oleh '
            'admin Loopify sebelum ditampilkan kepada pengguna.',
            style: TextStyle(
              color: textMuted,
              fontSize: 13,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: textMuted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 19),
          ...children,
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    bool required = false,
    int maxLines = 1,
    int? maxLength,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textCapitalization: TextCapitalization.sentences,
      validator: validator ??
          (required
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Bagian ini wajib diisi';
                  }
                  return null;
                }
              : null),
      style: const TextStyle(
        color: textDark,
        fontSize: 14,
        height: 1.5,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: textMuted,
          fontSize: 13,
        ),
        filled: true,
        fillColor: inputColor,
        counterStyle: const TextStyle(
          color: textMuted,
          fontSize: 11,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 17,
          vertical: maxLines > 1 ? 17 : 19,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: primary,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: Color(0xFFD45656),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(
            color: Color(0xFFD45656),
            width: 1.4,
          ),
        ),
      ),
    );
  }
}