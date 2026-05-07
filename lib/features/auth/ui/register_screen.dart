import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isPasswordVisible = false;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController targetWaterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    weightController.addListener(() {
      final weight = double.tryParse(weightController.text) ?? 0;
      if (weight > 0) {
        int target = (weight * 33).toInt();
        targetWaterController.text = "$target ml";
      } else {
        targetWaterController.text = "";
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    targetWaterController.dispose();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', nameController.text.trim());
      await prefs.setString('userEmail', emailController.text.trim());
      await prefs.setDouble(
          'userWeight', double.tryParse(weightController.text) ?? 0);

      String targetText = targetWaterController.text.replaceAll(' ml', '');
      await prefs.setInt('targetWater', int.tryParse(targetText) ?? 0);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Kayıt Başarılı! Lütfen giriş yapın. ✅"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating));
        // Kayıt başarılıysa Login ekranına geri döner
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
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
                          child: const Icon(Icons.rocket_launch_rounded,
                              size: 50, color: Color(0xFF0EA5E9)),
                        ),
                        const SizedBox(height: 20),
                        const Text("Serüvene Katıl 🚀",
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0C4A6E),
                                letterSpacing: -0.5)),
                        const SizedBox(height: 10),
                        Text("Kişisel hedeflerini belirlemek için kayıt ol.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.blueGrey.shade600,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 30),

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
                                controller: nameController,
                                label: "Adınız",
                                icon: Icons.person_outline,
                                validator: (val) => (val == null || val.isEmpty)
                                    ? "Lütfen adınızı girin"
                                    : null,
                              ),
                              _buildTextFormField(
                                controller: emailController,
                                label: "E-posta",
                                icon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                validator: (val) =>
                                    (val == null || !val.contains("@"))
                                        ? "Geçerli bir e-posta girin"
                                        : null,
                              ),
                              _buildTextFormField(
                                controller: weightController,
                                label: "Kilonuz (kg)",
                                icon: Icons.monitor_weight_outlined,
                                keyboardType: TextInputType.number,
                                validator: (val) => (val == null || val.isEmpty)
                                    ? "Kilonuzu girmelisiniz"
                                    : null,
                              ),
                              _buildTextFormField(
                                controller: targetWaterController,
                                label: "Günlük Hedefiniz",
                                icon: Icons.water_drop_outlined,
                                readOnly: true, // Kullanıcı değiştiremez
                              ),
                              _buildTextFormField(
                                controller: passwordController,
                                label: "Şifre",
                                icon: Icons.lock_outline,
                                isPassword: !isPasswordVisible,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                      isPasswordVisible
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                      color: Colors.grey),
                                  onPressed: () => setState(() =>
                                      isPasswordVisible = !isPasswordVisible),
                                ),
                                validator: (val) =>
                                    (val == null || val.length < 6)
                                        ? "Şifre en az 6 karakter olmalı"
                                        : null,
                              ),

                              const SizedBox(height: 15),

                              // KAYIT BUTONU
                              SizedBox(
                                width: double.infinity,
                                height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0EA5E9),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15)),
                                    elevation: 5,
                                  ),
                                  onPressed: _register,
                                  child: const Text("Hesap Oluştur",
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ZATEN HESABIN VAR MI YÖNLENDİRMESİ
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("Zaten hesabın var mı?",
                                style: TextStyle(
                                    color: Colors.blueGrey.shade600,
                                    fontWeight: FontWeight.w500)),
                            TextButton(
                              onPressed: () => Navigator.pop(
                                  context), // Giriş ekranına geri döndürür
                              child: const Text("Giriş Yap",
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

  // YARDIMCI WIDGET OLUŞTURUCU FONKSİYON
  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        readOnly: readOnly,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(
          fontWeight: readOnly ? FontWeight.bold : FontWeight.normal,
          color: readOnly ? Colors.blue : Colors.black87,
        ),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: readOnly ? Colors.blue.shade50 : Colors.white,
          prefixIcon: Icon(icon, color: readOnly ? Colors.blue : Colors.grey),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
