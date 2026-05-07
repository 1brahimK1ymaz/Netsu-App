import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../cubit/water_cubit.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Haftalık Analiz 📊",
            style: TextStyle(
                fontWeight: FontWeight.w900, color: Color(0xFF0C4A6E))),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE0F2FE), Colors.white],
            stops: [0.0, 0.3],
          ),
        ),
        child: BlocBuilder<WaterCubit, WaterState>(
          builder: (context, state) {
            // 📊 CANLI VERİ HESAPLAMALARI
            double totalWeekly =
                state.history.fold(0.0, (sum, item) => sum + item.amount) /
                    1000;

            Map<int, double> dailyAmounts = {
              1: 0,
              2: 0,
              3: 0,
              4: 0,
              5: 0,
              6: 0,
              7: 0
            };
            int goalReachedDays = 0;

            for (var record in state.history) {
              int day = record.time.weekday;
              dailyAmounts[day] = (dailyAmounts[day] ?? 0) + record.amount;
            }

            dailyAmounts.forEach((day, amount) {
              if (amount >= state.dailyGoal) goalReachedDays++;
            });

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildLiveSummaryCard(
                        totalWeekly, state.currentWater, goalReachedDays),
                    const SizedBox(height: 25),
                    _buildLiveChartSection(
                        dailyAmounts, state.dailyGoal.toDouble()),
                    const SizedBox(height: 25),
                    _buildStatTiles(dailyAmounts),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLiveSummaryCard(
      double totalWeekly, int currentDay, int reachedDays) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF0C4A6E), Color(0xFF0EA5E9)]),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withValues(alpha: 0.3), // GÜNCELLENDİ
              blurRadius: 15,
              offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("BU HAFTA TOPLAM",
              style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.1)),
          const SizedBox(height: 8),
          Text("${totalWeekly.toStringAsFixed(1)} Litre",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900)),
          const Divider(color: Colors.white24, height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _miniInfo("Bugün", "$currentDay ml"),
              _miniInfo("Başarı", "$reachedDays Gün Hedef ✅"),
            ],
          )
        ],
      ),
    );
  }

  Widget _miniInfo(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15)),
      ],
    );
  }

  Widget _buildLiveChartSection(Map<int, double> data, double goal) {
    // 📏 DİNAMİK TAVAN HESAPLAMA
    double maxAmount =
        data.values.isEmpty ? 0 : data.values.reduce((a, b) => a > b ? a : b);
    double dynamicMaxY = maxAmount > 3500 ? maxAmount + 500 : 4000;

    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(15, 20, 15, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.04), // GÜNCELLENDİ
              blurRadius: 20)
        ],
      ),
      child: BarChart(
        BarChartData(
          maxY: dynamicMaxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (g) => const Color(0xFF0C4A6E),
              tooltipRoundedRadius: 8,
            ),
          ),
          gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (v) => FlLine(
                  color:
                      Colors.blueGrey.withValues(alpha: 0.05))), // GÜNCELLENDİ
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, m) {
                  const days = ['', 'Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pa'];

                  // GÜNCELLENDİ: if bloğuna süslü parantez eklendi
                  if (v.toInt() <= 0 || v.toInt() >= days.length) {
                    return const SizedBox();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(days[v.toInt()],
                        style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  );
                },
              ),
            ),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(7, (i) {
            int dayIndex = i + 1;
            double amount = data[dayIndex] ?? 0;
            return BarChartGroupData(
              x: dayIndex,
              barRods: [
                BarChartRodData(
                  toY: amount,
                  width: 18,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                  color:
                      amount >= goal ? Colors.amber : const Color(0xFF0EA5E9),
                  backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: dynamicMaxY,
                      color: Colors.blueGrey
                          .withValues(alpha: 0.03)), // GÜNCELLENDİ
                )
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildStatTiles(Map<int, double> dailyAmounts) {
    double maxVal = dailyAmounts.values.reduce((a, b) => a > b ? a : b);
    double avgVal =
        dailyAmounts.values.where((v) => v > 0).fold(0.0, (a, b) => a + b) / 7;

    return Row(
      children: [
        _statTile("En İyi", "${(maxVal / 1000).toStringAsFixed(1)}L",
            Icons.star_rounded, Colors.amber),
        const SizedBox(width: 15),
        _statTile("Haftalık Ort.", "${(avgVal / 1000).toStringAsFixed(1)}L",
            Icons.insights_rounded, Colors.blue),
      ],
    );
  }

  Widget _statTile(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02), // GÜNCELLENDİ
                  blurRadius: 10)
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 10),
            Text(label,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(value,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B))),
          ],
        ),
      ),
    );
  }
}
