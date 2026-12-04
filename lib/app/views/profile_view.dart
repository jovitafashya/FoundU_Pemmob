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
    appBar: const StudentAppBar(),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppTheme.lavender,
                  child: Obx(
                    () => Text(
                      _initials(c.userName.value),
                      style: const TextStyle(
                        color: AppTheme.purple,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Text(
                    c.userName.value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                      color: AppTheme.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Obx(
                  () => Text(
                    c.userEmail.value,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionTitle(
          'Informasi akun',
          subtitle: 'Pastikan pemilik barang bisa menghubungimu.',
        ),
        const SizedBox(height: 14),
        Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email kampus',
                  prefixIcon: Icon(Icons.email_outlined),
                  helperText: 'Email kampus digunakan untuk masuk.',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp',
                  prefixIcon: Icon(Icons.phone_outlined),
                  hintText: '08xxxxxxxxxx',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    if (!_form.currentState!.validate()) return;
                    await c.saveProfile(_name.text, _email.text, _phone.text);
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
        Card(
          child: ListTile(
            leading: const Icon(Icons.lock_outline, color: AppTheme.purple),
            title: const Text('Ubah password'),
            subtitle: const Text('Perbarui keamanan akunmu'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _changePassword,
          ),
        ),
        const SizedBox(height: 22),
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
            'FoundU • Lost & Found Universitas Jenderal Soedirman',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.muted, fontSize: 11),
          ),
        ),
          ],
        ),
      ),
    ),
  );

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
  }

  Future<void> _changePassword() async {
    final oldPass = TextEditingController();
    final newPass = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password saat ini'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password baru'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Perbarui'),
          ),
        ],
      ),
    );
    if (saved == true) {
      c.showMessage(
        newPass.text.length >= 6
            ? 'Password berhasil diperbarui untuk sesi demo.'
            : 'Password baru minimal 6 karakter.',
      );
    }
    oldPass.dispose();
    newPass.dispose();
  }
}
