import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'core/constants.dart';
import 'core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: AdminConstants.supabaseUrl,
    publishableKey: AdminConstants.supabaseAnonKey,
  );
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'GentleWear Admin',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.theme,
      initialRoute: AppRoutes.login,
      getPages: AppPages.routes,
    );
  }
}
