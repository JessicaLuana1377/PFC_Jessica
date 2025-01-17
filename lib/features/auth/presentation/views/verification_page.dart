import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

import '../../../../core/settings/styled_widgets.dart';

class VerificationPage extends StatelessWidget {
  VerificationPage({super.key});

  final viewModel = GetIt.I<AuthViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            viewModel.logOut();
            viewModel.navigate(routeLogInPage);
          },
          icon: const Icon(CupertinoIcons.arrow_left),
        ),
      ),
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
                const Text(
                  "Verificação de email",
                  style: textStyleTitle,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 100),
                const Text(""),
                const SizedBox(height: 100),
                const Text(
                  "O email de verificação foi enviado. Se você não "
                  "recebeu clique no botão abaixo para reenviar o email.",
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    viewModel.sendVerificationEmail();
                  },
                  child: const Text(
                    "Reenviar email",
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
