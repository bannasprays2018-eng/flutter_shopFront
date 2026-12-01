import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/home_provider.dart';
import 'providers/wishlist_provider.dart';
import 'screens/about_screen.dart';
import 'screens/account_screen.dart';
import 'screens/addresses_screen.dart';
import 'screens/all_diy_sprays_screen.dart';
import 'screens/automotive_shop_screen.dart';
import 'screens/fix_car_scratch_screen.dart';
import 'screens/fluorescent_sprays_screen.dart';
import 'screens/heat_resistant_screen.dart';
import 'screens/home_screen.dart';
import 'screens/krayon_diy_sprays_screen.dart';
import 'screens/login_screen.dart';
import 'screens/metal_protect_screen.dart';
import 'screens/metallic_range_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/restore_wood_screen.dart';
import 'screens/shade_card_screen.dart';
import 'screens/try_it_yourself_screen.dart';
import 'screens/wishlist_screen.dart';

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
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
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
          '/automotive': (context) => const AutomotiveShopScreen(),
          '/need/restore-wood': (context) => const RestoreWoodScreen(),
          '/metal-protect': (context) => const MetalProtectScreen(),
          '/heat-resistant': (context) => const HeatResistantScreen(),
          '/metallic-range': (context) => const MetallicRangeScreen(),
          '/krayon-diy-sprays': (context) => const KrayonDiySpraysScreen(),
          '/fluorescent-sprays': (context) => const FluorescentSpraysScreen(),
          '/all-diy-sprays': (context) => const AllDiySpraysScreen(),
          '/try-it-yourself': (context) => const TryItYourselfScreen(),
          '/about': (context) => const AboutScreen(),
          '/wishlist': (context) => const WishlistScreen(),
          '/account': (context) => const AccountScreen(),
          '/account/profile': (context) => const ProfileScreen(),
          '/account/orders': (context) => const OrdersScreen(),
          '/account/addresses': (context) => const AddressesScreen(),
          '/account/wishlist': (context) => const WishlistScreen(),
        },
      ),
    );
  }
}
