import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'widgets/foundu_widgets.dart';

class StartupView extends StatelessWidget {
  const StartupView({super.key, required this.error, required this.onRetry});

  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.lavender,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.manage_search_rounded,
                  color: AppTheme.purple,
                  size: 36,
                ),
              ),
              const SizedBox(height: 18),
              const BrandMark(inverse: false),
              const SizedBox(height: 10),
              Text(
                error == null
                    ? 'Menyiapkan ruang temuan kampus…'
                    : 'FoundU belum dapat dibuka',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error == null
                    ? 'Data lokal sedang disiapkan. Sebentar ya.'
                    : 'Periksa penyimpanan browser, lalu coba lagi.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.muted, height: 1.5),
              ),
              const SizedBox(height: 22),
              if (error == null)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
