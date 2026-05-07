import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/splash/splash_screen.dart';
import 'features/water/cubit/water_cubit.dart';

void main() async {
  // 1. Flutter motorunun ve eklentilerin (SharedPreferences, PDF vb.)
  // hazır olduğundan emin oluyoruz.
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const NetSuApp());
}

class NetSuApp extends StatelessWidget {
  const NetSuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // 2. Uygulama genelinde kullanılacak Cubit'leri başlatıyoruz.
        // Artık ThemeCubit'e ihtiyacımız yok, sildik.
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => WaterCubit()),
      ],
      child: MaterialApp(
        title: 'NetSu',
        debugShowCheckedModeBanner: false,

        // 3. TEMA AYARLARI (Sabit Ferah Mavi Tema)
        // Karanlık modu kaldırdığımız için sadece light theme kullanıyoruz.
        themeMode: ThemeMode.light,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          primaryColor: const Color(0xFF0EA5E9),
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          // Uygulama genelindeki yazı tipi ve renk uyumunu buradan merkezi yönetebilirsin
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0EA5E9),
            surface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
          ),
        ),

        // İlk açılış ekranı (Logonun göründüğü yer)
        home: const SplashScreen(),
      ),
    );
  }
}
