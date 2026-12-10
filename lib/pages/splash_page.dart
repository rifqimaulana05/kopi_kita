import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'home_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), _next);
  }

  void _next() {
    _timer?.cancel();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.greenDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                    color: AppColors.sand, shape: BoxShape.circle),
                child: const Icon(Icons.local_cafe,
                    size: 38, color: AppColors.green),
              ),
              const SizedBox(height: 24),
              const Text('Kopi Kita',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text('Kopi Enak,\nHari Lebih Baik',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      height: 1.15,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              const Text('Diseduh segar, dibuat sepenuh hati.',
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.green,
                  ),
                  child: const Text('Mulai'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
