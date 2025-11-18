import 'package:get/get.dart';
import '../../views/splash/splash_screen.dart';
import '../../views/auth/signin_screen.dart';
import '../../views/auth/signup_screen.dart';
import '../../views/home/home_screen.dart';
import '../../views/home/servers_screen.dart';
import '../../views/home/upgrade_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/paywall_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => OnboardingScreen(),
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.signIn,
      page: () => const SignInScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.signUp,
      page: () => const SignUpScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.servers,
      page: () => const ServersScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.upgrade,
      page: () => const UpgradeScreen(),
      transition: Transition.upToDown,
    ),
    GetPage(
      name: AppRoutes.paywall,
      page: () => const PaywallScreen(),
      transition: Transition.upToDown,
    ),
  ];
}
