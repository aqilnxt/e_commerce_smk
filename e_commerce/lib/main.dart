import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/core/services/auth_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/storage_service.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

void main() async {
  // Engine Flutter harus siap sebelum SharedPreferences dan Hive diakses
  WidgetsFlutterBinding.ensureInitialized();

  // Sesi 10: Data simbol tanggal id_ID wajib dimuat sebelum DateFormat('dd MMM yyyy', 'id_ID') dipakai
  await initializeDateFormatting('id_ID', null);

  // Harus selesai sebelum AuthService memanggil FirebaseAuth.instance
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final storageService = await Get.putAsync(() => StorageService().init());
  await Get.putAsync(() => AuthService().init());

  runApp(
    GetMaterialApp(
      title: "KicksStore",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: storageService.themeMode,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}
