import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

import '../../../../core/settings/styled_widgets.dart';

class ForgotPasswordPage extends StatelessWidget {
  ForgotPasswordPage({super.key});

  final viewModel = GetIt.I<AuthViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Recuperar senha", style: textStyleTitle),
                const SizedBox(height: 100),
                const Text(
                  "Digite o seu e-mail abaixo para receber as instruções de "
                  "recuperação de senha. ",
                ),
                const SizedBox(height: 15),
                styledTextField(
                  "Email",
                  viewModel.email,
                  false,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    viewModel.sendPasswordResetEmail();
                    viewModel.showSnackMessage(
                      context,
                      "Um email para reset de password foi enviado no seu email",
                    );
                    viewModel.navigateWithReplacement(routeWrapper);
                  },
                  child: const Text("Enviar email"),
                ),
                const SizedBox(height: 150),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
