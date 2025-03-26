import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/features/auth/presentation/views/forgot_password_page.dart';
import 'package:pfc_app/features/auth/presentation/views/log_in_page.dart';
import 'package:pfc_app/features/auth/presentation/views/sign_up_page.dart';
import 'package:pfc_app/features/auth/presentation/views/verification_page.dart';
import 'package:pfc_app/features/auth/presentation/views/wrapper.dart';
import 'package:pfc_app/features/ble/presentation/view/scan_page.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';
import 'package:pfc_app/features/home/presentation/home_page.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_page.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_table_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_project_home_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_table_page.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/calibration_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';

class AppRoutes {
  // Mapeando as rotas e suas respectivas telas
  static Map<String, WidgetBuilder> routes = {
    routeLogInPage: (context) => const LogInPage(),
    routeSignUpPage: (context) => SignUpPage(),
    routeForgotPasswordPage: (context) => ForgotPasswordPage(),
    routeVerificationPage: (context) => VerificationPage(),
    routeWrapper: (context) => const Wrapper(),
    routeHomePage: (context) => const HomePage(),
    routeExpHomePage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as ProjectsEntity;
      return ReaderProjectHomePage(me: arg);
    },
    routeReaderHomePage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as ExpModel;
      return ReaderPage(me: arg);
    },
    routeReaderChartPage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as ReaderViewModel;
      return ReaderChartPage(viewModel: arg);
    },
    routeReaderTablePage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as ReaderViewModel;
      return ReaderTablePage(viewModel: arg);
    },
    routeCalHomePage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as ExpModel;
      return CalibrationPage(me: arg);
    },
    routeCalChartPage: (context) {
      final arg =
          ModalRoute.of(context)?.settings.arguments as CalibrationViewModel;
      return CalibrationChartPage(viewModel: arg);
    },
    routeCalTablePage: (context) {
      final arg =
          ModalRoute.of(context)?.settings.arguments as CalibrationViewModel;
      return CalibrationTablePage(viewModel: arg);
    },
    routeScanPage: (context) => const ScanPage(),
  };
}
