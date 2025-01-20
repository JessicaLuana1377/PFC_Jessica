import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/styled_widgets.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseAuth auth = GetIt.I<FirebaseAuth>();
  late String currentUser;
  final viewModel = GetIt.I<AuthViewModel>();

  @override
  void initState() {
    currentUser = auth.currentUser!.displayName!;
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
            buildImage(auth.currentUser!.photoURL),
            const SizedBox(height: 50.0),
            const Text("HomePage"),
            const SizedBox(height: 50.0),
            Text(currentUser, style: textStyleTitle),
            const SizedBox(height: 50.0),
            ElevatedButton(
              onPressed: () {
                viewModel.logOut();
              },
              child: const Text("LogOut"),
            ),
            const SizedBox(height: 1.0),
            ElevatedButton(
              onPressed: () {
                viewModel.deleteCurrentAccount();
              },
              child: const Text("Apagar conta"),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      // Retorna um widget substituto caso a URL seja nula ou vazia
      return const Placeholder(
        fallbackHeight: 100,
        fallbackWidth: 100,
      );
    }

    // Retorna a imagem a partir da URL
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(
            Icons.error); // Mostra um ícone de erro caso a imagem falhe
      },
    );
  }
}
