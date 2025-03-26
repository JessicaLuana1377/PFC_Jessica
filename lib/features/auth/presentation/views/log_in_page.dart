import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/settings.dart';
import 'package:pfc_app/core/utils/build_image.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

import '../../../../core/settings/styled_widgets.dart';

class LogInPage extends StatefulWidget {
  const LogInPage({super.key});

  @override
  State<LogInPage> createState() => _LogInPageState();
}

class _LogInPageState extends State<LogInPage> {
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
                  const Text("Login", style: textStyleTitle),
                  const SizedBox(height: 50.0),
                  styledTextField(
                    "Email",
                    viewModel.email,
                    false,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 10.0),
                  styledTextField("Senha", viewModel.password, true),
                  const SizedBox(height: 5),
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () {
                        viewModel.navigate(routeForgotPasswordPage);
                      },
                      child: const Text(
                        "Esqueceu a senha?",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: linkColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      viewModel.logInWithEmailAndPassword();
                    },
                    child: const Text("Entrar"),
                  ),
                  const SizedBox(height: 10),
                  AnimatedBuilder(
                    animation: viewModel.logInWithGoogleCommand,
                    builder: (constext, child) {
                      return viewModel.logInWithGoogleCommand.isRunning
                          ? const CircularProgressIndicator()
                          : SizedBox(
                            width: 240,
                            child: ElevatedButton(
                              onPressed: () {
                                viewModel.logInWithGoogleCommand.execute();
                              },
                              child: Row(
                                children: [
                                  SizedBox(
                                    height: 30,
                                    width: 30,
                                    child: buildImage(
                                      imageAsset:
                                          "assets/images/googleMenor.png",
                                    ),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Text("Entrar com o Google"),
                                  ),
                                ],
                              ),
                            ),
                          );
                    },
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Ainda não tem uma conta?"),
                      InkWell(
                        onTap: () {
                          viewModel.navigate(routeSignUpPage);
                        },
                        child: const Text(
                          " Criar conta",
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
