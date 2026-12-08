import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../routes/app_routes.dart';
import '../services/demo_auth.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim().toLowerCase();
    final isAdmin = DemoAuth.isAdmin(email, _password.text);
    if (DemoAuth.isAdminEmail(email) && !isAdmin) {
      Get.find<FoundUController>().showMessage('Password admin tidak sesuai.');
      return;
    }
    Get.find<FoundUController>().signIn(email, admin: isAdmin);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final cardWidth = screenWidth >= 700
        ? (screenWidth * .30).clamp(290.0, 460.0).toDouble()
        : screenWidth - 48;
    final compactLayout = screenWidth >= 700;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF21134D), Color(0xFF35206F), Color(0xFF51369A)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 4,
              left: 8,
              child: SafeArea(
                child: IconButton(
                  tooltip: 'Kembali ke halaman sebelumnya',
                  onPressed: () {
                    if (Get.key.currentState?.canPop() ?? false) {
                      Get.back<void>();
                    } else {
                      Get.offAllNamed<void>(AppRoutes.home);
                    }
                  },
                  style: IconButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: .12),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
            ),
            SafeArea(
              child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: cardWidth,
                child: Column(
                  children: [
                    const BrandMark(),
                    const SizedBox(height: 8),
                    const Text(
                      'Platform Lost & Found Kampus',
                      style: TextStyle(color: Color(0xFFD5CEEF), fontSize: 14),
                    ),
                    SizedBox(height: compactLayout ? 17 : 26),
                    Container(
                      padding: EdgeInsets.all(compactLayout ? 20 : 23),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F7FC),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .16),
                            blurRadius: 35,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: Text(
                                'Masuk ke Akun',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ),
                            SizedBox(height: compactLayout ? 15 : 22),
                            const Text(
                              'Email',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                hintText: 'Nama@mhs.unsoed.ac.id',
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 12,
                                ),
                              ),
                              validator: (value) {
                                final email = value?.trim().toLowerCase() ?? '';
                                if (!email.contains('@')) {
                                  return 'Masukkan alamat email yang valid';
                                }
                                if (!DemoAuth.isAdminEmail(email) &&
                                    !email.endsWith('@mhs.unsoed.ac.id')) {
                                  return 'Gunakan email @mhs.unsoed.ac.id';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 11),
                            const Text(
                              'Password',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _password,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                hintText: 'Masukkan password',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 12,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (value) =>
                                  value == null || value.length < 6
                                  ? 'Password minimal 6 karakter'
                                  : null,
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => _showInfo(
                                  'Atur ulang password',
                                  'Silahkan hubungi administrator kampus melalui email foundu@admin.ac.id',
                                ),
                                child: const Text('Lupa password?'),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _signIn,
                                  child: Ink(
                                    height: 46,
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFF657FE8),
                                          Color(0xFF7846A9),
                                        ],
                                      ),
                                    ),
                                    child: const Center(
                                      child: Text(
                                        'Masuk',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Center(
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 2,
                                children: [
                                  const Text(
                                    'Belum punya akun?',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.muted,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Get.toNamed(AppRoutes.register),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    child: const Text('Daftar sekarang'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Laporkan dan Temukan Barangmu Kembali',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfo(String title, String message) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Mengerti'),
        ),
      ],
    ),
  );
}
