import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/water_record.dart';

// --- STATE (DURUM) SINIFI ---
class WaterState extends Equatable {
  final int currentWater; // Bugün içilen toplam (faydalı) miktar
  final int dailyGoal; // Günlük hedef (Örn: 2500)
  final List<WaterRecord> history; // Tüm içim geçmişi

  const WaterState({
    this.currentWater = 0,
    this.dailyGoal = 2500,
    this.history = const [],
  });

  WaterState copyWith({
    int? currentWater,
    int? dailyGoal,
    List<WaterRecord>? history,
  }) {
    return WaterState(
      currentWater: currentWater ?? this.currentWater,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      history: history ?? this.history,
    );
  }

  @override
  List<Object> get props => [currentWater, dailyGoal, history];
}

// --- CUBIT (MANTIK) SINIFI ---
class WaterCubit extends Cubit<WaterState> {
  WaterCubit() : super(const WaterState());

  String _currentUserEmail = '';

  // 🧪 Bilimsel Hidrasyon Katsayıları
  // İçeceklerin vücutta bıraktığı net su oranını hesaplar.
  double _getHydrationFactor(String type) {
    switch (type.toLowerCase()) {
      case 'coffee':
      case 'kahve':
        return 0.8; // Kahve içince %80'i su sayılır
      case 'tea':
      case 'çay':
        return 0.9; // Çay içince %90'ı su sayılır
      case 'juice':
      case 'meyve suyu':
        return 1.0;
      default:
        return 1.0; // Saf Su ve diğerleri %100
    }
  }

  // 📥 Kullanıcı Verilerini Yükle
  Future<void> loadUserData(String email) async {
    _currentUserEmail = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();

    final historyStringList =
        prefs.getStringList('history_$_currentUserEmail') ?? [];
    final goal = prefs.getInt('goal_$_currentUserEmail') ?? 2500;

    final history =
        historyStringList.map((e) => WaterRecord.fromJson(e)).toList();

    // Sadece bugüne ait kayıtların hidrasyon toplamını hesapla
    int todayWater = 0;
    DateTime now = DateTime.now();
    for (var record in history) {
      if (record.time.year == now.year &&
          record.time.month == now.month &&
          record.time.day == now.day) {
        todayWater +=
            (record.amount * _getHydrationFactor(record.type)).toInt();
      }
    }

    emit(state.copyWith(
      currentWater: todayWater,
      dailyGoal: goal,
      history: history,
    ));
  }

  // 💾 Verileri Kalıcı Kaydet
  void _saveData() async {
    if (_currentUserEmail.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();

    final historyStringList = state.history.map((e) => e.toJson()).toList();
    await prefs.setStringList('history_$_currentUserEmail', historyStringList);
    await prefs.setInt('goal_$_currentUserEmail', state.dailyGoal);
  }

  // 💧 Yeni İçecek Ekle (GÜNCELLENDİ 🚀)
  void addWater(int amount, {String type = 'Su'}) {
    final record = WaterRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Benzersiz ID
      amount: amount,
      time: DateTime.now(),
      type: type,
    );

    // Listeye en başa ekle (Zaman çizelgesinde en üstte görünmesi için)
    final newHistory = List<WaterRecord>.from(state.history)..insert(0, record);

    // Hidrasyon katsayısına göre net su miktarını hesapla
    int hydrationAmount = (amount * _getHydrationFactor(type)).toInt();

    // State'i güncelle
    emit(state.copyWith(
      currentWater: state.currentWater + hydrationAmount,
      history: newHistory,
    ));

    // Her eklemeden sonra hafızaya kaydet
    _saveData();
  }

  // 🗑️ Kayıt Sil
  void deleteRecord(String id) {
    try {
      final recordToDelete = state.history.firstWhere((e) => e.id == id);
      final newHistory = state.history.where((e) => e.id != id).toList();

      // Silinen içeceğin sağladığı suyu toplamdan düş (Katsayıyı unutma!)
      int hydrationAmount =
          (recordToDelete.amount * _getHydrationFactor(recordToDelete.type))
              .toInt();

      emit(state.copyWith(
        currentWater: state.currentWater - hydrationAmount,
        history: newHistory,
      ));
      _saveData();
    } catch (e) {
      // Kayıt bulunamazsa hata verme
    }
  }

  // 🔙 Son İşlemi Geri Al
  void undoWater() {
    if (state.history.isEmpty) return;
    deleteRecord(state.history.first.id);
  }

  // 🎯 Günlük Su Hedefini Güncelleyen Fonksiyon
  void updateDailyGoal(int newGoal) {
    if (newGoal > 0) {
      emit(state.copyWith(dailyGoal: newGoal));
      _saveData(); // Hedefin cihaz hafızasında kalıcı olması için eklendi
    }
  }

  // 🔄 Tüm Su Verilerini Sıfırla (Çıkış yapıldığında kullanılır)
  void resetData() {
    _currentUserEmail = ''; // Çıkış yapıldığında hafızadaki emaili temizle
    emit(const WaterState()); // State'i tamamen ilk varsayılan haline döndür
  }
}
