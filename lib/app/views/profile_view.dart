import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final c = Get.find<FoundUController>();
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: c.userName.value);
    _email = TextEditingController(text: c.userEmail.value);
    _phone = TextEditingController(text: c.userPhone.value);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const StudentAppBar(
      title: 'Profil saya',
      showProfileAction: false,
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
          children: [
            _profileSummary(),
            const SizedBox(height: 26),
            const SectionTitle(
              'Informasi akun',
              subtitle: 'Pastikan pemilik barang bisa menghubungimu.',
            ),
            const SizedBox(height: 16),
            Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _email,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'Email kampus',
                      prefixIcon: Icon(Icons.email_outlined),
                      helperText: 'Email kampus digunakan untuk masuk.',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor WhatsApp',
                      prefixIcon: Icon(Icons.phone_outlined),
                      hintText: '08xxxxxxxxxx',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () async {
                        if (!c.isAuthenticated.value) {
                          c.requireAuthentication();
                          return;
                        }
                        if (!_form.currentState!.validate()) return;
                        await c.saveProfile(
                          _name.text,
                          _email.text,
                          _phone.text,
                        );
                        c.showMessage('Profil berhasil diperbarui.');
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Simpan perubahan'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppTheme.lavender,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: AppTheme.purple),
                  SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'Akun ini berjalan dalam mode demo. Pengubahan password belum tersedia.',
                      style: TextStyle(
                        color: AppTheme.ink,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: c.logout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari akun'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFB44555),
                side: const BorderSide(color: Color(0xFFE8CBD0)),
                minimumSize: const Size.fromHeight(49),
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                'FoundU · Lost & Found Universitas Jenderal Soedirman',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.muted, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _profileSummary() => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          CircleAvatar(
            radius: 31,
            backgroundColor: AppTheme.lavender,
            child: Obx(
              () => Text(
                _initials(c.userName.value),
                style: const TextStyle(
                  color: AppTheme.purple,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    c.userName.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppTheme.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Obx(
                  () => Text(
                    c.userEmail.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF6F1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Mahasiswa',
                    style: TextStyle(
                      color: AppTheme.green,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }
}
