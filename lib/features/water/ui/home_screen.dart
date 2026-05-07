import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:confetti/confetti.dart';
import '../cubit/water_cubit.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _waveController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _waveController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  // 🏆 DİNAMİK TEBRİK MESAJLARI (Senin istediğin %25, %50... mantığı)
  Widget _buildDynamicHeader(double percent) {
    String title = "Su Hayattır! 💧";
    String subtitle = "Hadi, ilk bardağınla başla!";
    IconData icon = Icons.water_drop_outlined;
    Color color = Colors.blueGrey;

    if (percent > 0 && percent < 0.25) {
      title = "Güzel Başlangıç! 🚀";
      subtitle = "Vücudun uyanmaya başladı.";
      icon = Icons.bolt;
      color = Colors.orangeAccent;
    } else if (percent >= 0.25 && percent < 0.50) {
      title = "%25 Tamamlandı! 📉";
      subtitle = "Çeyrek yol bitti, harikasın.";
      icon = Icons.trending_up;
      color = Colors.blueAccent;
    } else if (percent >= 0.50 && percent < 0.75) {
      title = "Yolun Yarısı! 🌓";
      subtitle = "%50 Oldu bile, enerjin yerinde!";
      icon = Icons
          .battery_charging_full; // GÜNCELLENDİ: 'icon =' eksikti, eklendi!
      color = Colors.cyan;
    } else if (percent >= 0.75 && percent < 1.0) {
      title = "Neredeyse Bitti! 🔥";
      subtitle = "%75 Oldu, hedefe çok az kaldı.";
      icon = Icons.whatshot;
      color = Colors.deepOrange;
    } else if (percent >= 1.0) {
      title = "TEBRİKLER! 🎉";
      subtitle = "%100 Başarı! Bugün bir su kahramanısın.";
      icon = Icons.emoji_events;
      color = Colors.green;
    }

    return Column(
      children: [
        Icon(icon, size: 50, color: color),
        const SizedBox(height: 10),
        Text(title,
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w900, color: color)),
        const SizedBox(height: 5),
        Text(subtitle,
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.blueGrey.shade600)),
      ],
    );
  }

  void _showCustomAddSheet(BuildContext context) {
    String selectedDrink = 'Su';
    final TextEditingController amountController =
        TextEditingController(text: "250");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  top: 25,
                  left: 25,
                  right: 25),
              decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 20),
                  const Text("Özel İçecek Ekle",
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0C4A6E))),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _drinkOption('Su', '💧', selectedDrink,
                          () => setModalState(() => selectedDrink = 'Su')),
                      _drinkOption('Kahve', '☕', selectedDrink,
                          () => setModalState(() => selectedDrink = 'Kahve')),
                      _drinkOption('Çay', '🍵', selectedDrink,
                          () => setModalState(() => selectedDrink = 'Çay')),
                      _drinkOption('M.Suyu', '🧃', selectedDrink,
                          () => setModalState(() => selectedDrink = 'M.Suyu')),
                    ],
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: "Miktar (ml)",
                      prefixIcon:
                          const Icon(Icons.edit, color: Color(0xFF0EA5E9)),
                      filled: true,
                      fillColor: Colors.blue.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0C4A6E),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15))),
                      onPressed: () {
                        final amount = int.tryParse(amountController.text) ?? 0;
                        if (amount > 0) {
                          context
                              .read<WaterCubit>()
                              .addWater(amount, type: selectedDrink);
                          Navigator.pop(context);
                        }
                      },
                      child: const Text("KAYDET",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _drinkOption(
      String name, String emoji, String selectedDrink, VoidCallback onTap) {
    bool isSelected = selectedDrink == name;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0EA5E9) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isSelected ? Colors.transparent : Colors.grey.shade200,
              width: 2),
        ),
        child: Column(children: [
          Text(emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(height: 4),
          Text(name,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.blueGrey))
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCustomAddSheet(context),
        backgroundColor: const Color(0xFF0C4A6E), // Daha koyu ve belirgin
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE0F2FE), Colors.white])),
        child: BlocConsumer<WaterCubit, WaterState>(
          listener: (context, state) {
            // GÜNCELLENDİ: Süslü parantezler eklendi
            if (state.currentWater >= state.dailyGoal && state.dailyGoal > 0) {
              _confettiController.play();
            }
          },
          builder: (context, state) {
            double percent =
                (state.currentWater / state.dailyGoal).clamp(0.0, 1.0);

            return Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDynamicHeader(percent), // Üstteki dinamik yazı alanı
                    const SizedBox(height: 40),
                    // 🌊 DALGALI DAİRE (Glow Efektli)
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                              color: const Color(0xFF0EA5E9)
                                  .withValues(alpha: 0.2), // GÜNCELLENDİ
                              blurRadius: 40,
                              spreadRadius: 10),
                          const BoxShadow(
                              // GÜNCELLENDİ: const eklendi
                              color: Colors.white,
                              blurRadius: 2,
                              spreadRadius: -2)
                        ],
                      ),
                      child: ClipOval(
                        child: AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: WavePainter(
                                  animationValue: _waveController.value,
                                  fillPercent: percent),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("${(percent * 100).toInt()}%",
                                        style: const TextStyle(
                                            fontSize: 50,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF0C4A6E))),
                                    Text(
                                        "${state.currentWater} / ${state.dailyGoal} ml",
                                        style: const TextStyle(
                                            color: Color(0xFF0C4A6E),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    // 🔘 KOYU VE ŞIK BUTONLAR
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _styledQuickButton(
                            context, "200 ml", 200, Icons.local_drink_rounded),
                        const SizedBox(width: 25),
                        _styledQuickButton(
                            context, "500 ml", 500, Icons.opacity_rounded),
                      ],
                    )
                  ],
                ),
                ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirectionality: BlastDirectionality.explosive,
                    colors: const [Colors.blue, Colors.green, Colors.orange]),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _styledQuickButton(
      BuildContext context, String label, int amount, IconData icon) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        context.read<WaterCubit>().addWater(amount);
      },
      child: Container(
        width: 110,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFF0C4A6E), // Koyu Lacivert Premium Görünüm
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF0C4A6E)
                    .withValues(alpha: 0.3), // GÜNCELLENDİ
                blurRadius: 15,
                offset: const Offset(0, 8))
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final double animationValue;
  final double fillPercent;
  WavePainter({required this.animationValue, required this.fillPercent});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF38BDF8);
    final path = Path();
    final yOffset = size.height * (1 - fillPercent);
    path.moveTo(0, yOffset);
    for (double i = 0; i <= size.width; i++) {
      path.lineTo(
          i,
          yOffset +
              sin((i / size.width * 2 * pi) + (animationValue * 2 * pi)) * 8);
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
