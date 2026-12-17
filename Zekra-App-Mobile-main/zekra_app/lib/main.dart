import 'package:flutter/material.dart';
import 'package:zekra_app/Cache_Helper/cache_helper.dart';
import 'package:zekra_app/Screens/daily_task_screen.dart';
import 'package:zekra_app/Screens/forget_password_screen.dart';
import 'package:zekra_app/Screens/otp_screen.dart';
import 'package:zekra_app/Screens/sign_in_screen.dart';
import 'package:zekra_app/Screens/sign_up_screen.dart';
import 'package:zekra_app/Screens/profile_screen.dart';
import 'package:zekra_app/network/constants_and_endpoints.dart';
import 'package:zekra_app/network/dio_helper.dart';
import 'package:zekra_app/routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  DioHelper.init();
  accessToken = CacheHelper.getData(key: 'token') ?? noToken;
  print('Access Token on app start: $accessToken');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      home: accessToken != noToken ? const DailyTasksScreen() : const LoginScreen(),
      // home: const ForgotPasswordScreen(),
       routes: AppRoutes.routes,
       
      // initialRoute: SignupScreen.routeName, // or DailyTasksScreen.routeName
    );
  }
}
