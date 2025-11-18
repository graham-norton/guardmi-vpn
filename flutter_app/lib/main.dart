import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:get_storage/get_storage.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/themes/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/vpn_controller.dart';
import 'controllers/server_controller.dart';
import 'services/storage_service.dart';
import 'services/api_service.dart';
import 'services/client_api_service.dart';
import 'services/revenue_cat_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Google Mobile Ads
  await MobileAds.instance.initialize();

  // Initialize GetStorage for local data persistence
  await GetStorage.init();

  // Initialize services (in order of dependency)
  await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => RevenueCatService().init());
  await Get.putAsync(() => ApiService().init());
  await Get.putAsync(() => ClientApiService().init());

  // Initialize controllers
  Get.put(AuthController());
  Get.put(VpnController());
  Get.put(ServerController());

  runApp(const GuardmiApp());
}

class GuardmiApp extends StatelessWidget {
  const GuardmiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Guardmi VPN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppRoutes.splash,
      getPages: AppPages.routes,
      defaultTransition: Transition.fade,
    );
  }
}
