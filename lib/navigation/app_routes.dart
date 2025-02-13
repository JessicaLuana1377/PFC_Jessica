import 'package:flutter/material.dart';
import 'package:pfc_app/features/auth/presentation/views/forgot_password_page.dart';
import 'package:pfc_app/features/auth/presentation/views/log_in_page.dart';
import 'package:pfc_app/features/auth/presentation/views/sign_up_page.dart';
import 'package:pfc_app/features/auth/presentation/views/verification_page.dart';
import 'package:pfc_app/features/auth/presentation/views/wrapper.dart';
import 'package:pfc_app/temporario/calibration_page.dart';
import 'package:pfc_app/temporario/home_page.dart';

import '../core/settings/constants.dart';

class AppRoutes {
  // Mapeando as rotas e suas respectivas telas
  static Map<String, WidgetBuilder> routes = {
    routeLogInPage: (context) => const LogInPage(),
    routeSignUpPage: (context) => SignUpPage(),
    routeForgotPasswordPage: (context) => ForgotPasswordPage(),
    routeVerificationPage: (context) => VerificationPage(),
    routeWrapper: (context) => const Wrapper(),
    routeHomePage: (context) => const HomePage(),
    routeCalibration: (context) => const CalibrationPage(),
  };
}
