import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:pfc_app/features/auth/presentation/views/log_in_page.dart';
import 'package:pfc_app/features/auth/presentation/views/verification_page.dart';
import 'package:pfc_app/features/auth/domain/auth_status.dart';
// import 'package:pfc_app/home/home_page.dart';
import 'package:pfc_app/temporario/home_page.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  final viewModel = GetIt.I<AuthViewModel>();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        if (viewModel.status == AuthStatus.disconnected) {
          return const LogInPage();
        } else if (viewModel.status == AuthStatus.connectedUnverified) {
          return VerificationPage();
        } else if (viewModel.status == AuthStatus.connectedVerified) {
          return const HomePage();
        } else {
          return const Scaffold(
            body: Center(
              child: Text("Error"),
            ),
          );
        }
      },
    );
  }
}
