import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_theme.dart';

/// Memilih foto dari galeri/file dan mengembalikan byte gambar ke formulir.
class PhotoPickerField extends StatefulWidget {
  const PhotoPickerField({
    super.key,
    required this.photoBytes,
    required this.onChanged,
  });

  final Uint8List? photoBytes;
  final ValueChanged<Uint8List?> onChanged;

  @override
  State<PhotoPickerField> createState() => _PhotoPickerFieldState();
}

class _PhotoPickerFieldState extends State<PhotoPickerField> {
  final _picker = ImagePicker();

  Future<void> _choosePhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 78,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 8 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ukuran foto harus di bawah 8 MB.')),
      );
      return;
    }
    widget.onChanged(bytes);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (widget.photoBytes case final bytes?) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.memory(
            bytes,
            width: double.infinity,
            height: 190,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: 8),
      ] else
        Container(
          width: double.infinity,
          height: 132,
          decoration: BoxDecoration(
            color: AppTheme.lavender,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.purple.withValues(alpha: .18)),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                color: AppTheme.purple,
                size: 34,
              ),
              SizedBox(height: 7),
              Text(
                'Tambahkan foto agar barang mudah dikenali',
                style: TextStyle(color: AppTheme.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      Row(
        children: [
          OutlinedButton.icon(
            onPressed: _choosePhoto,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(
              widget.photoBytes == null ? 'Pilih foto dari file' : 'Ganti foto',
            ),
          ),
          if (widget.photoBytes != null) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () => widget.onChanged(null),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Hapus'),
            ),
          ],
        ],
      ),
      const Text(
        'Foto tersimpan di perangkat bersama data barang.',
        style: TextStyle(color: AppTheme.muted, fontSize: 11),
      ),
    ],
  );
}
