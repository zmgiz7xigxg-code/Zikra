// import all screens here
import 'package:zekra_app/Screens/otp_screen.dart';
import 'package:zekra_app/Screens/previous_days_tasks_screen.dart';
import 'package:zekra_app/Screens/profile_screen.dart';
import 'package:zekra_app/Screens/sign_in_screen.dart';
import 'package:zekra_app/Screens/sign_up_screen.dart';
import 'package:zekra_app/Screens/daily_task_screen.dart';
import 'package:zekra_app/Screens/create_new_password.dart';
import 'package:zekra_app/Screens/forget_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:zekra_app/Screens/statistics_screen.dart';
class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    LoginScreen.routeName: (_) => const LoginScreen(),
    SignupScreen.routeName: (_) => const SignupScreen(),
    DailyTasksScreen.routeName: (_) => const DailyTasksScreen(),
    ProfileScreen.routeName: (_) => const ProfileScreen(),
    StatisticsScreen.routeName: (_) => const StatisticsScreen(),
    PreviousDaysScreen.routeName: (_) => const PreviousDaysScreen(),
    CreateNewPasswordScreen.routeName: (_) => const CreateNewPasswordScreen(),
    ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
    OtpResetPasswordScreen.routeName: (context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final email = args['email'] as String;
    return OtpResetPasswordScreen(email: email);
  },
  };
}