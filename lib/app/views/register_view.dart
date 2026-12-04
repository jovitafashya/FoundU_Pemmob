import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../routes/app_routes.dart';
import '../services/demo_auth.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = Get.find<FoundUController>();
    controller.userPhone.value = _phone.text.trim();
    await controller.signIn(
      _email.text.trim().toLowerCase(),
      admin: false,
      name: _name.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width >= 700;
    final cardWidth = compact ? (width * .36).clamp(360.0, 470.0).toDouble() : width - 48;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF21134D), Color(0xFF35206F), Color(0xFF51369A)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: cardWidth,
                child: Column(
                  children: [
                    const BrandMark(),
                    const SizedBox(height: 8),
                    const Text('Platform Lost & Found Kampus',
                        style: TextStyle(color: Color(0xFFD5CEEF), fontSize: 14)),
                    const SizedBox(height: 22),
                    Container(
                      padding: EdgeInsets.all(compact ? 22 : 23),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F7FC),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .16), blurRadius: 35, offset: const Offset(0, 15))],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(child: Text('Buat Akun Baru', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppTheme.ink))),
                            const SizedBox(height: 18),
                            _label('Nama Lengkap'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              decoration: _decoration('Masukkan nama lengkap', Icons.person_outline),
                              validator: (value) => value == null || value.trim().isEmpty ? 'Nama lengkap wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            _label('Email Kampus'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: _decoration('nama@mhs.unsoed.ac.id', Icons.mail_outline),
                              validator: (value) {
                                final email = value?.trim().toLowerCase() ?? '';
                                if (!email.endsWith('@mhs.unsoed.ac.id')) {
                                  return 'Gunakan email kampus @mhs.unsoed.ac.id';
                                }
                                if (email == DemoAuth.adminEmail) {
                                  return 'Email ini khusus untuk akun admin';
                                }
                                return null;
                              },
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 5),
                              child: Text('Gunakan email kampus (@mhs.unsoed.ac.id)', style: TextStyle(fontSize: 11, color: AppTheme.muted)),
                            ),
                            const SizedBox(height: 11),
                            _label('Nomor WhatsApp'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _phone,
                              keyboardType: TextInputType.phone,
                              decoration: _decoration('08xxxxxxxxxx', Icons.phone_iphone_outlined),
                              validator: (value) {
                                final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                                return digits.length < 9 ? 'Masukkan nomor WhatsApp yang valid' : null;
                              },
                            ),
                            const SizedBox(height: 12),
                            _label('Password'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscurePassword,
                              decoration: _decoration('Minimal 6 karakter', Icons.lock_outline).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                ),
                              ),
                              validator: (value) => value == null || value.length < 6 ? 'Password minimal 6 karakter' : null,
                            ),
                            const SizedBox(height: 12),
                            _label('Konfirmasi Password'),
                            const SizedBox(height: 7),
                            TextFormField(
                              controller: _confirmation,
                              obscureText: _obscureConfirmation,
                              decoration: _decoration('Ulangi password', Icons.lock_reset_outlined).copyWith(
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscureConfirmation = !_obscureConfirmation),
                                  icon: Icon(_obscureConfirmation ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                ),
                              ),
                              validator: (value) => value != _password.text ? 'Konfirmasi password belum sama' : null,
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Color(0xFF657FE8), Color(0xFF7846A9)]),
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: TextButton(
                                  onPressed: _register,
                                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                                  child: const Text('Daftar', style: TextStyle(fontWeight: FontWeight.w800)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Center(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  const Text('Sudah punya akun? ', style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                                  TextButton(
                                    onPressed: () => Get.offNamed(AppRoutes.login),
                                    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 2)),
                                    child: const Text('Masuk di sini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.ink));

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 19, color: const Color(0xFF4C4A58)),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE7E6EA))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE7E6EA))),
      );
}
