import 'dart:convert';

class WaterRecord {
  final String id; // Geçmişten kayıt silebilmek için benzersiz kimlik (ZORUNLU)
  final int amount; // İçilen miktar
  final DateTime time; // İçilen zaman
  final String type; // İçecek türü (Su, Kahve, Çay vb.)

  WaterRecord({
    required this.id,
    required this.amount,
    required this.time,
    this.type = 'Su', // GÜNCELLENDİ: Varsayılan her zaman 'Su' olarak ayarlandı
  });

  // Hafızaya (SharedPreferences) kaydetmek için veriyi Map'e çeviriyoruz
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'time': time.toIso8601String(),
      'type': type, // Hafızaya yazarken türü de ekliyoruz
    };
  }

  // Hafızadan okurken Map'i tekrar WaterRecord objesine çeviriyoruz
  factory WaterRecord.fromMap(Map<String, dynamic> map) {
    return WaterRecord(
      id: map['id'],
      amount: map['amount'],
      time: DateTime.parse(map['time']),
      // GÜNCELLENDİ: Eski kayıtlar (türü olmayanlar) uygulamayı çökertmesin diye varsayılan olarak 'Su' atanır
      type: map['type'] ?? 'Su',
    );
  }

  String toJson() => json.encode(toMap());
  factory WaterRecord.fromJson(String source) =>
      WaterRecord.fromMap(json.decode(source));
}
