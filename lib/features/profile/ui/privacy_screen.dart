import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../auth/ui/login_screen.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Gizlilik",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Icon(Icons.shield_outlined, size: 100, color: Colors.blue.shade400),
            const SizedBox(height: 24),
            const Text(
              "Verileriniz Bizimle Güvende",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              "NetSu, kişisel sağlık verilerinizi (kilo, su tüketimi) sadece kendi cihazınızın hafızasında tutar. Verilerinizi asla üçüncü şahıslarla paylaşmayız.",
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            // --- TIKLANABİLİR LİSTE ÖĞELERİ ---
            _buildPrivacyTile(
              context,
              icon: Icons.description_outlined,
              title: "Kullanım Şartları",
              onTap: () => _showInfoDialog(
                context,
                "Kullanım Şartları",
                "NetSu uygulamasını kullanarak, sağlıklı yaşam hedeflerinize ulaşmak için verilerinizi cihazınızda işlememize izin vermiş olursunuz. Verileriniz sadece sizin cihazınızda kalır.",
              ),
            ),

            const SizedBox(height: 16),

            _buildPrivacyTile(
              context,
              icon: Icons.cookie_outlined,
              title: "Çerez Politikası",
              onTap: () => _showInfoDialog(
                context,
                "Çerez Politikası",
                "Uygulamamız, deneyiminizi iyileştirmek için sadece cihaz yerelinde çalışan teknik yapılandırmaları ve oturum verilerini kullanır.",
              ),
            ),

            const SizedBox(height: 16),

            // VERİLERİ SİL BUTONU (KIRMIZI ÇERÇEVELİ)
            GestureDetector(
              onTap: () => _showDeleteConfirmation(context),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.red.shade100, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      "Verilerimi Sil",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.red.shade200,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- YARDIMCI WIDGETLAR ---

  Widget _buildPrivacyTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue.shade50, width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10), // 🚀 ÇÖZÜLEN KISIM BURASI (alpha: eklendi)
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue.shade400),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // --- POPUP FONKSİYONLARI ---

  void _showInfoDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Tamam", style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Emin misiniz?",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          content: const Text(
              "Tüm su içme geçmişiniz, ayarlarınız ve yerel verileriniz kalıcı olarak silinecek. Bu işlem geri alınamaz."),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("İptal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () async {
                // 1. Cihazdaki tüm verileri temizle
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                if (context.mounted) {
                  // 2. Kullanıcıyı uygulamadan atıp Login ekranına yönlendir
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
              child: const Text("Verileri Sil"),
            ),
          ],
        );
      },
    );
  }
}
