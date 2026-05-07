import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Cubit'e erişmek için
import '../../auth/cubit/auth_cubit.dart'; // Kendi dosya yoluna göre ayarla

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  // Şık bir düzenleme penceresi (Dialog) açar
  void _showEditDialog(BuildContext context, String title, String currentValue,
      Function(String) onSave) {
    final TextEditingController controller =
        TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text("$title Düzenle",
            style: const TextStyle(
                fontWeight: FontWeight.w900, color: Color(0xFF0C4A6E))),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.blue.shade50,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("İptal", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0EA5E9),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              // Yeni değeri kaydetme işlemi burada tetiklenir
              onSave(controller.text);
              Navigator.pop(context);
            },
            child: const Text("Kaydet", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🚀 DİNAMİK VERİ ÇEKME İŞLEMİ
    // AuthCubit state'i içindeki değişken isimlerin 'userName' ve 'userEmail' değilse, kendi değişken isimlerine göre burayı düzeltmelisin.
    final authState = context.watch<AuthCubit>().state;
    // Örnek: Eğer değişken adların name ve email ise
    final String currentName = authState.userName ?? "Kullanıcı";
    final String currentEmail = authState.email ?? "kullanici@gmail.com";
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Hesap Ayarları",
            style: TextStyle(
                fontWeight: FontWeight.w900, color: Color(0xFF0C4A6E))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF0C4A6E)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F2FE), Color(0xFFF8FAFC)],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            physics: const BouncingScrollPhysics(),
            children: [
              // 👤 PROFİL BİLGİLERİ BÖLÜMÜ
              _buildSectionHeader("Profil Bilgileri"),
              Container(
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.person_outline_rounded,
                      title: "Ad Soyad",
                      subtitle: currentName, // 🚀 Dinamik İsim Geliyor
                      color: Colors.blue,
                      onTap: () => _showEditDialog(context, "İsim", currentName,
                          (newValue) {
                        // Burada AuthCubit içindeki ismi güncelleme fonksiyonunu çağırabilirsin
                        // Örn: context.read<AuthCubit>().updateName(newValue);
                      }),
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.email_outlined,
                      title: "E-Posta",
                      subtitle: currentEmail, // 🚀 Dinamik E-Posta Geliyor
                      color: Colors.teal,
                      onTap: () => _showEditDialog(
                          context, "E-Posta", currentEmail, (newValue) {
                        // Burada AuthCubit içindeki maili güncelleme fonksiyonunu çağırabilirsin
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // 🛡️ GÜVENLİK BÖLÜMÜ
              _buildSectionHeader("Güvenlik"),
              Container(
                decoration: _cardDecoration(),
                child: Column(
                  children: [
                    _buildSettingsTile(
                      icon: Icons.lock_reset_rounded,
                      title: "Şifre Değiştir",
                      subtitle: "Son değişim: 3 ay önce",
                      color: Colors.orange,
                      onTap: () {
                        // Şifre değiştirme sayfasına yönlendirme
                      },
                    ),
                    _buildDivider(),
                    _buildSettingsTile(
                      icon: Icons.delete_forever_rounded,
                      title: "Hesabı Kapat",
                      subtitle: "Tüm verileriniz kalıcı olarak silinir",
                      color: Colors.redAccent,
                      isDestructive: true,
                      onTap: () {
                        // Silme onay penceresi
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),
              const Center(
                child: Text(
                  "NetSu v1.0.4 - 2026",
                  style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Bölüm Başlıkları
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(title,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0EA5E9),
              letterSpacing: 1.1)),
    );
  }

  // Kart Dekorasyonu
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(25),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withValues(alpha: 0.03), // 🚀 GÜNCELLENDİ
            blurRadius: 20,
            offset: const Offset(0, 10))
      ],
    );
  }

  // Ayırıcı Çizgi
  Widget _buildDivider() {
    return Divider(
        height: 1, color: Colors.grey.shade100, indent: 70, endIndent: 20);
  }

  // Modern Ayar Satırı
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle), // 🚀 GÜNCELLENDİ
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(title,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color:
                  isDestructive ? Colors.redAccent : const Color(0xFF0C4A6E))),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400)),
      trailing:
          const Icon(Icons.edit_note_rounded, color: Colors.grey, size: 22),
      onTap: onTap,
    );
  }
}
