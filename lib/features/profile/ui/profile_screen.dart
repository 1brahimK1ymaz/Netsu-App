import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'account_settings_screen.dart';
import 'privacy_screen.dart';
import 'reminders_screen.dart';
import '../../auth/ui/login_screen.dart';
import '../../water/cubit/water_cubit.dart';
import '../../auth/cubit/auth_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // 🎯 HEDEF GÜNCELLEME PENCERESİ (DIALOG)
  void _showGoalUpdateDialog(BuildContext context, int currentGoal) {
    final TextEditingController goalController =
        TextEditingController(text: currentGoal.toString());

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Günlük Hedefi Belirle",
            style: TextStyle(
                fontWeight: FontWeight.w900, color: Color(0xFF0C4A6E))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Günlük su içme hedefinizi mililitre (ml) cinsinden giriniz.",
              style: TextStyle(color: Colors.blueGrey, fontSize: 13),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: goalController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.blue.shade50,
                suffixText: "ml",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0EA5E9),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final int? newGoal = int.tryParse(goalController.text);
              if (newGoal != null && newGoal > 0) {
                context.read<WaterCubit>().updateDailyGoal(newGoal);
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Hedefiniz başarıyla güncellendi! 💧'),
                      backgroundColor: Colors.green),
                );
              }
            },
            child: const Text("Kaydet", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFFF8FAFC);
    const cardColor = Colors.white;
    const textColor = Color(0xFF0C4A6E);
    const subTextColor = Colors.blueGrey;

    final int currentGoal = context.watch<WaterCubit>().state.dailyGoal;

    return Scaffold(
      backgroundColor: bgColor,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // 🌊 PREMIUM MAVİ HEADER (DİNAMİK İSİM BURADA ÇALIŞACAK)
            _buildHeader(context),

            // 🏆 BAŞARILARIM
            _buildSectionTitle("Başarılarım", subTextColor),
            _buildAchievementsList(cardColor, textColor),

            const SizedBox(height: 10),

            // ⚙️ MODERN AYARLAR LİSTESİ
            _buildSectionTitle("Hesap ve Uygulama", subTextColor),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildModernMenuTile(
                    context,
                    cardColor: cardColor,
                    textColor: textColor,
                    icon: Icons.flag_circle_outlined,
                    title: "Günlük Hedef",
                    color: Colors.indigo,
                    trailing: Text(
                      "${currentGoal}ml",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                          fontSize: 16),
                    ),
                    onTap: () => _showGoalUpdateDialog(context, currentGoal),
                  ),

                  _buildModernMenuTile(
                    context,
                    cardColor: cardColor,
                    textColor: textColor,
                    icon: Icons.person_outline_rounded,
                    title: "Hesap Ayarları",
                    color: Colors.blue,
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AccountSettingsScreen())),
                  ),

                  _buildModernMenuTile(
                    context,
                    cardColor: cardColor,
                    textColor: textColor,
                    icon: Icons.notifications_active_outlined,
                    title: "Hatırlatıcı Ayarları",
                    color: Colors.orange,
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RemindersScreen())),
                  ),

                  _buildModernMenuTile(
                    context,
                    cardColor: cardColor,
                    textColor: textColor,
                    icon: Icons.security_outlined,
                    title: "Gizlilik Politikası",
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PrivacyScreen())),
                  ),

                  _buildModernMenuTile(
                    context,
                    cardColor: cardColor,
                    textColor: textColor,
                    icon: Icons.history_rounded,
                    title: "Hayat Boyu Toplam",
                    color: Colors.purple,
                    trailing: const Text("145L",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                            fontSize: 16)),
                  ),

                  const SizedBox(height: 10),

                  // 🔴 ÇIKIŞ YAP
                  _buildModernMenuTile(
                    context,
                    cardColor: cardColor,
                    textColor: Colors.redAccent,
                    icon: Icons.logout_rounded,
                    title: "Çıkış Yap",
                    color: Colors.redAccent,
                    showChevron: false,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          title: const Text("Çıkış Yap"),
                          content: const Text(
                              "Hesabınızdan çıkış yapmak istediğinize emin misiniz?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text("İptal",
                                  style: TextStyle(color: Colors.grey)),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                context.read<WaterCubit>().resetData();
                                Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const LoginScreen()),
                                  (route) => false,
                                );
                              },
                              child: const Text("Çıkış Yap",
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- UI YARDIMCI WIDGETLAR ---

  Widget _buildHeader(BuildContext context) {
    // 1. AuthCubit'in anlık durumunu dinliyoruz
    final authState = context.watch<AuthCubit>().state;

    // 2. Varsayılan isim
    String displayName = "Kullanıcı";

    // 3. 🚀 ÇÖZÜM: Sadece giriş başarılıysa (AuthSuccess) email değişkenini okuyoruz
    if (authState is AuthSuccess) {
      // E-postanın @ işaretinden önceki kısmını al (örn: ibrahim@gmail.com -> ibrahim)
      String emailPart = authState.email
          .split('@')
          .first; // GÜNCELLENDİ: Daha önce düzelttiğimiz userEmail ismiyle uyumlu hale getirildi.

      // İsmin ilk harfini büyük yapıp daha şık görünmesini sağlıyoruz
      if (emailPart.isNotEmpty) {
        displayName = emailPart[0].toUpperCase() + emailPart.substring(1);
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, bottom: 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.white,
            child:
                Icon(Icons.person_rounded, size: 60, color: Color(0xFF0EA5E9)),
          ),
          const SizedBox(height: 15),
          Text(
            displayName, // 🚀 İSİM ARTIK GİRİŞ YAPAN KİŞİYE GÖRE DEĞİŞECEK
            style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const Text(
            "Sıvı Mühendisi",
            style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
                fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsList(Color cardColor, Color textColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), // GÜNCELLENDİ
              blurRadius: 20)
        ],
      ),
      child: SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _badge("İlk Yudum", "💧", true, textColor),
            _badge("Su Ustası", "👑", false, textColor),
            _badge("Erkenci Kuş", "🌅", true, textColor),
          ],
        ),
      ),
    );
  }

  Widget _badge(String label, String icon, bool unlocked, Color textColor) {
    return SizedBox(
      width: 90,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: unlocked
                  ? const Color(0xFF0EA5E9)
                      .withValues(alpha: 0.1) // GÜNCELLENDİ
                  : Colors.grey.withValues(alpha: 0.1), // GÜNCELLENDİ
              shape: BoxShape.circle,
            ),
            child: Text(icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: unlocked ? textColor : Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildModernMenuTile(BuildContext context,
      {required Color cardColor,
      required Color textColor,
      required IconData icon,
      required String title,
      required Color color,
      Widget? trailing,
      VoidCallback? onTap,
      bool showChevron = true}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), // GÜNCELLENDİ
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 15, color: textColor)),
        trailing: trailing ??
            (showChevron
                ? const Icon(Icons.chevron_right_rounded, color: Colors.grey)
                : null),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 25, 25, 15),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w900, color: color)),
      ),
    );
  }
}
