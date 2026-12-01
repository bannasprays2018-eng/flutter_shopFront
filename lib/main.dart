import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/home_provider.dart';
import 'screens/fix_car_scratch_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/shade_card_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system navigation bar & status bar styling for pure dark immersion
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const BannaShopfrontApp());
}

class BannaShopfrontApp extends StatelessWidget {
  const BannaShopfrontApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
      ],
      child: MaterialApp(
        title: 'Banna Sprays',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/login': (context) => const LoginScreen(),
          '/graffiti/shade-card': (context) => const ShadeCardScreen(),
          '/need/fix-a-car-scratch': (context) => const FixCarScratchScreen(),
        },
      ),
    );
  }
}
