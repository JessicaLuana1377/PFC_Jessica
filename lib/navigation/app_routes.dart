import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/features/auth/presentation/views/forgot_password_page.dart';
import 'package:pfc_app/features/auth/presentation/views/log_in_page.dart';
import 'package:pfc_app/features/auth/presentation/views/sign_up_page.dart';
import 'package:pfc_app/features/auth/presentation/views/verification_page.dart';
import 'package:pfc_app/features/auth/presentation/views/wrapper.dart';
import 'package:pfc_app/features/ble/presentation/view/scan_page.dart';
import 'package:pfc_app/features/home/presentation/home_page.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/presentation/view/buffer_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/buffer_page.dart';
import 'package:pfc_app/features/reader/presentation/view/buffer_table_page.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_page.dart';
import 'package:pfc_app/features/reader/presentation/view/calibration_table_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_chart_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_project_home_page.dart';
import 'package:pfc_app/features/reader/presentation/view/reader_table_page.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/buffer_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/calibration_view_model.dart';
import 'package:pfc_app/features/reader/presentation/viewmodel/reader_view_model.dart';
import 'package:pfc_app/navigation/exp_home_page_arg.dart';
import 'package:pfc_app/navigation/reader_exps_args.dart';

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
      final args = ModalRoute.of(context)?.settings.arguments as ExpHomePageArg;
      return ReaderProjectHomePage(
        me: args.project,
        dataSyncService: args.dataSyncService,
      );
    },
    routeReaderHomePage: (context) {
      final args = ModalRoute.of(context)?.settings.arguments as ReaderExpsArgs;
      return ReaderPage(me: args.exp, dataSyncService: args.dataSyncService);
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
      final args = ModalRoute.of(context)?.settings.arguments as ReaderExpsArgs;
      return CalibrationPage(
        me: args.exp,
        dataSyncService: args.dataSyncService,
      );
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
    routeBufferHomePage: (context) {
      final args = ModalRoute.of(context)?.settings.arguments as ReaderExpsArgs;
      return BufferPage(me: args.exp, dataSyncService: args.dataSyncService);
    },
    routeBufferChartPage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as BufferViewModel;
      return BufferChartPage(viewModel: arg);
    },
    routeBufferTablePage: (context) {
      final arg = ModalRoute.of(context)?.settings.arguments as BufferViewModel;
      return BufferTablePage(viewModel: arg);
    },
    routeScanPage: (context) => const ScanPage(),
  };
}
