import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main_navigation/main_screen.dart';
import 'register_screen.dart'; // Kayıt sayfasına gitmek için zorunlu import

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isPasswordVisible = false;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> _login() async {
    // Sadece form kurallara uyuyorsa (geçerli mail ve şifre yazıldıysa) içeri alır
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userEmail', emailController.text.trim());

      if (mounted) {
        // GİRİŞ BAŞARILI -> ANA SAYFAYA GİT
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ARKA PLAN
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE0F2FE),
                  Color(0xFFBAE6FD),
                  Color(0xFFF8FAFC)
                ],
              ),
            ),
          ),
          Positioned(
              top: -50,
              right: -50,
              child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue.withValues(alpha: 0.1)))),
          Positioned(
              bottom: -100,
              left: -50,
              child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF0EA5E9).withValues(alpha: 0.05)))),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.blue.withValues(alpha: 0.1),
                                    blurRadius: 30,
                                    spreadRadius: 5)
                              ]),
                          child: const Icon(Icons.water_drop_rounded,
                              size: 60, color: Color(0xFF0EA5E9)),
                        ),
                        const SizedBox(height: 25),
                        const Text("Tekrar Hoş Geldin! 👋",
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0C4A6E),
                                letterSpacing: -0.5)),
                        const SizedBox(height: 10),
                        Text("Hidrasyon verilerine ulaşmak için giriş yap.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.blueGrey.shade600,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 40),

                        Container(
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: [
                                BoxShadow(
                                    color:
                                        Colors.blueGrey.withValues(alpha: 0.05),
                                    blurRadius: 20,
                                    spreadRadius: 5)
                              ]),
                          child: Column(
                            children: [
                              _buildTextFormField(
                                  controller: emailController,
                                  icon: Icons.email_outlined,
                                  hintText: "E-Posta Adresi",
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'E-Posta boş bırakılamaz';
                                    }
                                    if (!value.contains('@')) {
                                      return 'Geçerli bir e-posta giriniz';
                                    }
                                    return null;
                                  }),
                              const SizedBox(height: 20),
                              _buildTextFormField(
                                  controller: passwordController,
                                  icon: Icons.lock_outline,
                                  hintText: "Şifre",
                                  isPassword: true,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Şifre boş bırakılamaz';
                                    }
                                    return null;
                                  }),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                    onPressed: () {},
                                    child: const Text("Şifremi Unuttum?",
                                        style: TextStyle(
                                            color: Color(0xFF0EA5E9),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13))),
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0EA5E9),
                                      foregroundColor: Colors.white,
                                      elevation: 5,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(15))),
                                  onPressed: _login,
                                  child: const Text("GİRİŞ YAP",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          letterSpacing: 1)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        // GMAIL BUTONU
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: BorderSide(
                                    color: Colors.blueGrey.shade100, width: 2),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15))),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          "Gmail ile giriş yakında eklenecek! 🚀"),
                                      behavior: SnackBarBehavior.floating));
                            },
                            icon: const Text("G",
                                style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900)),
                            label: const Text("Gmail ile Devam Et",
                                style: TextStyle(
                                    color: Color(0xFF0C4A6E),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // 🔴 KAYIT OL YÖNLENDİRMESİ 🔴
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Hesabın yok mu?",
                                style: TextStyle(
                                    color: Colors.blueGrey.shade600,
                                    fontWeight: FontWeight.w500)),
                            TextButton(
                              onPressed: () {
                                // BU KOD SENİ KESİNLİKLE REGISTER SAYFASINA ATACAKTIR
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const RegisterScreen()),
                                );
                              },
                              child: const Text("Kayıt Ol",
                                  style: TextStyle(
                                      color: Color(0xFF0EA5E9),
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField(
      {required TextEditingController controller,
      required IconData icon,
      required String hintText,
      bool isPassword = false,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !isPasswordVisible,
      validator: validator,
      style: const TextStyle(
          fontWeight: FontWeight.w500, color: Color(0xFF0C4A6E)),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.blueGrey.shade400),
        prefixIcon: Icon(icon, color: const Color(0xFF0EA5E9), size: 22),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Colors.blueGrey.shade400,
                    size: 20),
                onPressed: () =>
                    setState(() => isPasswordVisible = !isPasswordVisible))
            : null,
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.8),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.blueGrey.shade50)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 2)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 2)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 2)),
      ),
    );
  }
}
