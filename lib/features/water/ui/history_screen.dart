import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/water_cubit.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar:
          true, // Arka planın AppBar'ın altına akmasını sağlar
      appBar: AppBar(
        title: const Text(
          "İçim Geçmişi 📜",
          style:
              TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0C4A6E)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      // 1. ADIM: FERAH GRADIENT ARKA PLAN
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F2FE), Colors.white], // Açık mavi -> Beyaz
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<WaterCubit, WaterState>(
            builder: (context, state) {
              // Kayıtları yeniden eskiye (en son içilen en üstte) sıralamak için:
              final historyList = state.history.reversed.toList();

              if (historyList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_toggle_off,
                          size: 80,
                          color: Colors.blue
                              .withValues(alpha: 0.3)), // GÜNCELLENDİ
                      const SizedBox(height: 16),
                      const Text(
                        "Henüz bir kayıt bulunmuyor.",
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.blueGrey,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  // 📊 MODERN PROGRESS BAR (Glow Efektli)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 10),
                    child: Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue
                                .withValues(alpha: 0.15), // GÜNCELLENDİ
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: state.dailyGoal > 0
                              ? (state.currentWater / state.dailyGoal)
                                  .clamp(0.0, 1.0)
                              : 0.0,
                          backgroundColor: Colors.transparent,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF0EA5E9)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // 📜 ZAMAN ÇİZELGESİ (LİSTE)
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 30),
                      itemCount: historyList.length,
                      itemBuilder: (context, index) {
                        final record = historyList[index];
                        // Son elemanda çizgiyi uzatmamak için kontrol ediyoruz
                        bool isLast = index == historyList.length - 1;

                        // 🗑️ SWIPE TO DELETE (Sola Çek Sil)
                        return Dismissible(
                          // Güvenli silme işlemi için record.time benzersiz anahtar olarak kullanıldı
                          key: Key(record.time.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 25),
                            margin: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.redAccent,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.delete_sweep_rounded,
                                color: Colors.white, size: 30),
                          ),
                          onDismissed: (direction) {
                            context.read<WaterCubit>().deleteRecord(record.id);
                          },
                          child: _buildTimelineTile(record, isLast),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // 🪄 ZAMAN ÇİZELGESİ KART TASARIMI
  Widget _buildTimelineTile(dynamic record, bool isLast) {
    // 2. ADIM: DİNAMİK İKON VE RENK BELİRLEME
    IconData typeIcon;
    Color typeColor;

    if (record.type == 'Kahve') {
      typeIcon = Icons.coffee_rounded;
      typeColor = Colors.brown.shade500;
    } else if (record.type == 'Çay') {
      typeIcon = Icons.emoji_food_beverage_rounded;
      typeColor = Colors.red.shade400;
    } else if (record.type == 'M.Suyu' || record.type == 'Meyve Suyu') {
      typeIcon = Icons.local_drink_rounded;
      typeColor = Colors.orange.shade500;
    } else {
      // Varsayılan: Su
      typeIcon = Icons.water_drop_rounded;
      typeColor = const Color(0xFF0EA5E9);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // SOL TARAF: ZAMAN ÇİZGİSİ VE İKON
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.15), // GÜNCELLENDİ
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: typeColor.withValues(alpha: 0.4),
                      width: 2), // GÜNCELLENDİ
                ),
                child: Icon(typeIcon, color: typeColor, size: 22),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 45, // İki kayıt arasındaki bağlayıcı mavi çizgi
                  color: Colors.blue.withValues(alpha: 0.15), // GÜNCELLENDİ
                ),
            ],
          ),
          const SizedBox(width: 16),

          // SAĞ TARAF: BEYAZ GLOW KART
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(
                        alpha:
                            0.06), // GÜNCELLENDİ: Zarif ve yumuşak mavi gölge
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                title: Text(
                  "${record.amount} ml ${record.type}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: Color(0xFF0C4A6E), // Koyu lacivert şık yazı rengi
                  ),
                ),
                subtitle: Text(
                  // Saat ve dakikayı formatladık (Örn: 9:5 yerine 09:05)
                  "Saat: ${record.time.hour.toString().padLeft(2, '0')}:${record.time.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    color: Colors.blueGrey.shade400,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                // Kaydırılıp silinebildiğini hissettiren ipucu ikonu
                trailing: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 14, color: Colors.grey.shade300),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
