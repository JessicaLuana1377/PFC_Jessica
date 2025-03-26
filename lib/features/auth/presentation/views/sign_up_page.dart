import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/settings.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

import '../../../../core/settings/styled_widgets.dart';

class SignUpPage extends StatelessWidget {
  SignUpPage({super.key});

  final viewModel = GetIt.I<AuthViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.of(context).size.height,
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Criar conta", style: textStyleTitle),
                  const SizedBox(height: 50.0),
                  styledTextField("Nome", viewModel.name, false),
                  const SizedBox(height: 10.0),
                  styledTextField(
                    "Email",
                    viewModel.email,
                    false,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10.0),
                  styledTextField("Senha", viewModel.password, true),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.createAccount();
                    },
                    child: const Text("Criar conta"),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Já possui uma conta? "),
                      InkWell(
                        onTap: () {
                          viewModel.navigate(routeWrapper);
                        },
                        child: const Text(
                          "Entrar",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: linkColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
