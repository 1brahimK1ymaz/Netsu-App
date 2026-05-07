import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Klasör yapına uygun login importu
import '../auth/ui/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool onLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 💎 PREMIUM ARKA PLAN: Saf ve ferah bir derinlik algısı
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE0F2FE), // Sky Blue 100
                  Color(0xFFF8FAFC), // Slate 50
                ],
              ),
            ),
          ),

          // 📖 SAYFALAR
          PageView(
            controller: _controller,
            onPageChanged: (index) => setState(() => onLastPage = (index == 2)),
            children: [
              _buildPage(
                emoji: "🧬",
                badge: "AKILLI ANALİZ",
                title: 'Biyometrik Veri\nAlgoritması',
                description:
                    'NetSu, kilonuzu ve yaşam tarzınızı analiz ederek size en uygun hidrasyon planını bir mühendis titizliğiyle hazırlar.',
                features: [
                  {'icon': Icons.auto_awesome, 'text': 'Akıllı Hedef'},
                  {'icon': Icons.straighten, 'text': 'Hassas Ölçüm'},
                ],
              ),
              _buildPage(
                emoji: "☕",
                badge: "DENGELİ YAŞAM",
                title: 'Sıvı Mühendisliği\nve Denge',
                description:
                    'Sadece su değil; kahve, çay ve diğer içeceklerin vücudunuza olan net etkisini otomatik hesaplayın. Dengenizi koruyun!',
                features: [
                  {'icon': Icons.coffee_rounded, 'text': 'Net Etki'},
                  {'icon': Icons.bolt, 'text': 'Hızlı Kayıt'},
                ],
              ),
              _buildPage(
                emoji: "👑",
                badge: "OYUNUN PARÇASI OL",
                title: 'Rozetleri Topla\nZirveye Çık!',
                description:
                    'Günlük serilerinizi koruyun, özel başarı rozetlerini toplayın ve sağlıklı yaşamı bir başarı hikayesine dönüştürün.',
                features: [
                  {'icon': Icons.workspace_premium, 'text': 'Nadir Rozet'},
                  {'icon': Icons.local_fire_department, 'text': 'Seri Takibi'},
                ],
              ),
            ],
          ),

          // 🎮 ALT NAVİGASYON (GAME UI STYLE)
          Positioned(
            bottom: 50,
            left: 30,
            right: 30,
            child: Column(
              children: [
                SmoothPageIndicator(
                  controller: _controller,
                  count: 3,
                  effect: const ExpandingDotsEffect(
                    activeDotColor: Color(0xFF0EA5E9),
                    dotColor: Color(0xFFBAE6FD),
                    dotHeight: 6,
                    dotWidth: 6,
                    expansionFactor: 4,
                  ),
                ),
                const SizedBox(height: 35),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => _controller.jumpToPage(2),
                      child: Text("ATLA",
                          style: TextStyle(
                              color: Colors.blueGrey.shade400,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              fontSize: 12)),
                    ),
                    onLastPage
                        ? ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0EA5E9),
                              foregroundColor: Colors.white,
                              elevation: 10,
                              shadowColor: Colors.blue
                                  .withValues(alpha: 0.5), // 🚀 GÜNCELLENDİ
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                            ),
                            // KESİLEN KISIM BURADA TAMAMLANDI
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('isFirstTime',
                                  false); // Artık ilk giriş değil

                              if (context.mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen()),
                                );
                              }
                            },
                            child: const Text("BAŞLA",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2)),
                          )
                        : FloatingActionButton(
                            backgroundColor: const Color(0xFF0EA5E9),
                            foregroundColor: Colors.white,
                            elevation: 5,
                            onPressed: () => _controller.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            ),
                            child:
                                const Icon(Icons.arrow_forward_ios, size: 18),
                          ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- EKSİK OLAN SAYFA OLUŞTURUCU WIDGET ---
  Widget _buildPage({
    required String emoji,
    required String badge,
    required String title,
    required String description,
    required List<Map<String, dynamic>> features,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 70)),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1), // 🚀 GÜNCELLENDİ
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                  color: Color(0xFF0EA5E9),
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 1.2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                height: 1.2,
                color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 20),
          Text(
            description,
            style: TextStyle(
                fontSize: 15, color: Colors.blueGrey.shade600, height: 1.5),
          ),
          const SizedBox(height: 40),
          ...features.map((f) => Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Row(
                  children: [
                    Icon(f['icon'] as IconData,
                        color: const Color(0xFF0EA5E9), size: 22),
                    const SizedBox(width: 15),
                    Text(f['text'] as String,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF334155))),
                  ],
                ),
              )),
          const SizedBox(height: 100), // Alt butonlara yer açmak için
        ],
      ),
    );
  }
}
