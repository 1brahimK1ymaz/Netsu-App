import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/ui/login_screen.dart';
import '../auth/cubit/auth_cubit.dart';
import '../water/cubit/water_cubit.dart';
import '../main_navigation/main_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAppState();
  }

  Future<void> _checkAppState() async {
    // Splash ekranının en az 3 saniye ekranda kalmasını sağlar
    await Future.delayed(const Duration(seconds: 3));

    // SharedPreferences üzerinden ilk giriş kontrolü
    final prefs = await SharedPreferences.getInstance();
    final bool isFirstTime = prefs.getBool('isFirstTime') ?? true;

    // BÜTÜN 'await' (bekleme) işlemleri bittikten SONRA mounted kontrolü yapıyoruz.
    // Bu sayede "async gap" uyarılarının tamamı ortadan kalkar.
    if (!mounted) return;

    if (isFirstTime) {
      // 1. DURUM: EĞER İLK GİRİŞ İSE ONBOARDING (KARŞILAMA) EKRANINA GİT
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    } else {
      // 2. DURUM: İLK GİRİŞ DEĞİLSE OTURUM KONTROLÜ YAP
      final authState = context.read<AuthCubit>().state;

      if (authState is AuthSuccess) {
        // Kullanıcı giriş yapmışsa verilerini yükle ve ana sayfaya gönder
        context.read<WaterCubit>().loadUserData(authState.email);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      } else {
        // Giriş yapmamışsa login ekranına gönder
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isDark
                  ? const Color(0xFF1E293B)
                  : Colors.blue.shade100.withValues(
                      alpha: 0.5), // withOpacity yerine withValues kullanıldı
              Theme.of(context).scaffoldBackgroundColor,
            ],
            stops: const [0.0, 0.4],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.water_drop, size: 100, color: Colors.blue),
              SizedBox(height: 20),
              Text(
                "NetSu",
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                "PURITY THROUGH CLARITY",
                style: TextStyle(letterSpacing: 2, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
