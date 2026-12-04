import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/bindings/app_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'app/services/foundu_storage.dart';
import 'app/views/startup_view.dart';

/// Tampilkan layar pembuka selagi plugin dan penyimpanan lokal disiapkan.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FoundUBootstrap());
}

class FoundUBootstrap extends StatefulWidget {
  const FoundUBootstrap({super.key});

  @override
  State<FoundUBootstrap> createState() => _FoundUBootstrapState();
}

class _FoundUBootstrapState extends State<FoundUBootstrap> {
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    setState(() => _error = null);
    try {
      await Hive.initFlutter();
      await FoundUStorage.init();
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return const MyApp();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: StartupView(error: _error, onRetry: _initialize),
    );
  }
}

/// Widget akar: tema, binding awal, dan route aplikasi.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FoundU — Lost & Found UNSOED',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AppBinding(),
      initialRoute: AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
}
