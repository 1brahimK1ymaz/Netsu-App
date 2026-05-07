import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  // 🚀 ÇÖZÜM BURADA: Ana sınıfa bu değişkenleri ekliyoruz.
  // Böylece "state.userName" yazıldığında AuthInitial bile olsa hata vermez, sadece null döner.
  String? get userName => null;
  String? get email => null;

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  @override
  final String userName; // 'name' yerine 'userName' yapıldı
  @override
  final String email;

  const AuthSuccess(this.userName, this.email);

  @override
  List<Object?> get props => [userName, email];
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial()) {
    checkAuth(); // Uygulama açılır açılmaz hafızaya bak
  }

  // Hafızada giriş yapmış biri var mı kontrolü
  void checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    final name = prefs.getString('user_name');

    if (email != null && name != null) {
      emit(AuthSuccess(name, email));
    } else {
      emit(AuthInitial());
    }
  }

  void login(String email, String password) async {
    emit(AuthLoading());
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (email.isNotEmpty && password.isNotEmpty) {
        String generatedName = email.split('@')[0];
        if (generatedName.isNotEmpty) {
          generatedName =
              generatedName[0].toUpperCase() + generatedName.substring(1);
        }

        // Giriş yaptıktan sonra hafızaya kaydet
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', email);
        await prefs.setString('user_name', generatedName);

        emit(AuthSuccess(generatedName, email));
      } else {
        emit(const AuthError("Lütfen tüm alanları doldurun"));
      }
    } catch (e) {
      emit(AuthError("Bir hata oluştu: $e"));
    }
  }

  void register(String name, String email, String password) async {
    emit(AuthLoading());
    try {
      await Future.delayed(const Duration(seconds: 1));
      if (name.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
        // Kayıt olduktan sonra hafızaya kaydet
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_email', email);
        await prefs.setString('user_name', name);

        emit(AuthSuccess(name, email));
      } else {
        emit(const AuthError("Lütfen tüm alanları doldurun"));
      }
    } catch (e) {
      emit(AuthError("Bir hata oluştu: $e"));
    }
  }

  // Profil sayfasından ismi güncelleyip hafızaya kaydeder
  void updateProfileName(String newName) async {
    if (state is AuthSuccess) {
      final currentState = state as AuthSuccess;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', newName); // Hafızayı güncelle
      emit(AuthSuccess(newName, currentState.email)); // Ekranı güncelle
    }
  }

  // Çıkış yapınca hafızayı temizle
  void logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    emit(AuthInitial());
  }
}
