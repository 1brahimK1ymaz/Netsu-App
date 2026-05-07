import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Bloc işlemleri için eklendi
import 'package:netsu_app/features/water/ui/home_screen.dart';

// Cubit importları eklendi
import '../auth/cubit/auth_cubit.dart';
import '../water/cubit/water_cubit.dart';

// Geçmiş, İstatistik ve Profil ekranları
import '../water/ui/history_screen.dart';
import '../water/ui/stats_screen.dart';
import '../profile/ui/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // --- VERİLERİ ÇEKME İŞLEMİ ---
  @override
  void initState() {
    super.initState();
    // Sayfa yüklendiğinde Auth durumunu kontrol et
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthSuccess) {
      // Kullanıcının email adresine göre su geçmişini ve verilerini yükle
      context.read<WaterCubit>().loadUserData(authState.email);
    }
  }

  // Alt menüdeki sayfaların listesi
  final List<Widget> _pages = [
    const HomeScreen(), // 🚀 GÜNCELLENDİ: const eklendi
    const HistoryScreen(),
    const StatsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Cihazın karanlık modda olup olmadığını kontrol ediyoruz
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // IndexedStack kullanımı sayfalar arası geçişte verilerin sıfırlanmasını engeller
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              // Karanlık modda gölgeyi daha belirgin yapmak için renk ayarı
              color: isDark
                  ? Colors.black54
                  : Colors.grey.withValues(
                      alpha: 0.1), // 🚀 GÜNCELLENDİ: withValues kullanıldı
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          // Aktif sekme için büyüme ve parlama efekti
          selectedIconTheme: const IconThemeData(
            size: 30,
            shadows: [Shadow(color: Colors.blueAccent, blurRadius: 12)],
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: "HOME",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined),
              activeIcon: Icon(Icons.history),
              label: "HISTORY",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: "STATS",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: "PROFILE",
            ),
          ],
        ),
      ),
    );
  }
}
