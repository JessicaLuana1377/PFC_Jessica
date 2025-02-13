import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/core/utils/build_image.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late UserEntity currentUser;
  final viewModel = GetIt.I<HomePageViewModel>();

  @override
  void initState() {
    currentUser = viewModel.user!;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Calibrador de Sensor"),
      ),
      drawer: const Drawer(
        child: Padding(
          padding: EdgeInsets.all(30.0),
          child: Text("Olaaa"),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildImage(imageUrl: currentUser.photo),
            const SizedBox(height: 50.0),
            const Text("HomePage"),
            const SizedBox(height: 50.0),
            Text(currentUser.name ?? "Unknown", style: textStyleTitle),
            const SizedBox(height: 50.0),
            ElevatedButton(
              onPressed: () {
                authViewModel.logOut();
              },
              child: const Text("LogOut"),
            ),
            const SizedBox(height: 1.0),
            ElevatedButton(
              onPressed: () {
                authViewModel.deleteCurrentAccount();
              },
              child: const Text("Apagar conta"),
            ),
          ],
        ),
      ),
    );
  }
}
