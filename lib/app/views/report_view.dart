import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/foundu_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';
import 'widgets/photo_picker_field.dart';

const _customPickupPoint = 'Lainnya';
const _pickupPoints = [
  'Gedung A Fakultas Teknik',
  'UPT Unsoed',
  'Gedung B Feb',
  _customPickupPoint,
];

class ReportView extends StatefulWidget {
  const ReportView({super.key});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  final _key = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _foundLocation = TextEditingController();
  final _customPickupLocation = TextEditingController();
  final c = Get.find<FoundUController>();
  Uint8List? _photoBytes;
  String? _category;
  String? _location;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _foundLocation.dispose();
    _customPickupLocation.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!c.isAuthenticated.value) {
      c.requireAuthentication();
      return;
    }
    if (_isSubmitting) return;
    if (!_key.currentState!.validate()) {
      c.showMessage('Lengkapi kolom wajib di bagian atas formulir.');
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await c.addItem(
        name: _name.text,
        description: _description.text,
        category: _category!,
        location: _foundLocation.text.trim(),
        pickupPoint: _location == _customPickupPoint
            ? _customPickupLocation.text.trim()
            : _location!,
        photoBytes: _photoBytes,
      );
      if (!mounted) return;
      Get.offAllNamed(AppRoutes.home);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      c.showMessage('Laporan barang berhasil disimpan. Terima kasih!');
    } catch (_) {
      c.showMessage('Laporan gagal dikirim. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const StudentAppBar(title: 'Laporkan temuan'),
    body: Obx(
      () => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 610),
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(18, 28, 18, 28),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _key,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle(
                          'Laporkan Barang Temuan',
                          subtitle: 'Isi form berikut untuk melaporkan barang yang Anda temukan.',
                          accentUnderline: true,
                        ),
                        const SizedBox(height: 20),
                        _label('Nama barang'),
                        TextFormField(
                          controller: _name,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: Dompet hitam',
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Nama barang wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _label('Deskripsi dan ciri-ciri'),
                        TextFormField(
                          controller: _description,
                          maxLines: 4,
                          minLines: 3,
                          decoration: const InputDecoration(
                            hintText:
                                'Warna, merek, ciri khusus, atau isi barang...',
                          ),
                          validator: (v) => v == null || v.trim().length < 8
                              ? 'Deskripsi minimal 8 karakter'
                              : null,
                        ),
                        const SizedBox(height: 18),
                        _label('Foto barang (opsional)'),
                        PhotoPickerField(
                          photoBytes: _photoBytes,
                          onChanged: (bytes) =>
                              setState(() => _photoBytes = bytes),
                        ),
                        const SizedBox(height: 16),
                        _label('Kategori'),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue:
                              _category != null &&
                                  c.categories.contains(_category)
                              ? _category
                              : null,
                          decoration: const InputDecoration(
                            hintText: 'Pilih kategori',
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                          items: c.orderedCategories
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    v,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _category = v),
                          validator: (v) =>
                              v == null ? 'Pilih kategori barang' : null,
                        ),
                        const SizedBox(height: 16),
                        _label('Lokasi barang ditemukan'),
                        TextFormField(
                          controller: _foundLocation,
                          decoration: const InputDecoration(
                            hintText: 'Contoh: Kantin Fakultas Teknik',
                            prefixIcon: Icon(Icons.place_outlined),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Lokasi barang wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _label('Titik pengambilan'),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _pickupPoints.contains(_location)
                              ? _location
                              : null,
                          decoration: const InputDecoration(
                            hintText: 'Pilih titik pengambilan',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                          items: _pickupPoints
                              .map(
                                (point) => DropdownMenuItem(
                                  value: point,
                                  child: Text(
                                    point == _customPickupPoint
                                        ? 'Lainnya...'
                                        : point,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() {
                            _location = v;
                            if (v != _customPickupPoint) {
                              _customPickupLocation.clear();
                            }
                          }),
                          validator: (v) =>
                              v == null ? 'Pilih titik pengambilan' : null,
                        ),
                        if (_location == _customPickupPoint) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _customPickupLocation,
                            autofocus: true,
                            decoration: const InputDecoration(
                              labelText: 'Titik pengambilan lainnya',
                              hintText: 'Ketik lokasi pengambilan',
                              prefixIcon: Icon(
                                Icons.edit_location_alt_outlined,
                              ),
                            ),
                            validator: (value) =>
                                _location == _customPickupPoint &&
                                    (value == null || value.trim().isEmpty)
                                ? 'Tulis titik pengambilan'
                                : null,
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Text(
                          'Pilih lokasi yang tersedia atau pilih Lainnya untuk mengetik lokasi sendiri.',
                          style: TextStyle(color: AppTheme.muted, fontSize: 11),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: c.categories.isEmpty || _isSubmitting
                                ? null
                                : _submit,
                            icon: _isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded),
                            label: Text(
                              _isSubmitting ? 'Mengirim...' : 'Kirim laporan',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppTheme.ink,
      ),
    ),
  );
}
