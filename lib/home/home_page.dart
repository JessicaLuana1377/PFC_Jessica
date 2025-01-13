import 'package:flutter/material.dart';
import 'package:pfc_app/auth/service/auth_service.dart';

import '../auth/settings/globalTools.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _auth = AuthService(popUp);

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
            Text(_auth.user!.displayName!),
            Text("HomePage"),
            ElevatedButton(
              onPressed: () {
                _auth.logOut();
              },
              child: const Text("LogOut"),
            )
          ],
        ),
      ),
    );
  }
}
