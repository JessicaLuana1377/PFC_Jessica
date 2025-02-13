import 'package:flutter/material.dart';

Widget styledDrawer(Function() logOut, Function() deleteAccount,
    String? imageURL, String? name) {
  return Drawer(
    child: Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(children: [
        const Text(
          "Menu",
          style: TextStyle(
            fontSize: 30.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10.0),
        buildImage(imageURL),
        const SizedBox(height: 20.0),
        Text(
          name ?? "Sem nome",
          style: const TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 50.0),
        ElevatedButton(
          onPressed: logOut,
          child: const Text("LogOut"),
        ),
        const SizedBox(height: 1.0),
        ElevatedButton(
          onPressed: deleteAccount,
          child: const Text("Apagar conta"),
        ),
      ]),
    ),
  );
}

Widget buildImage(String? imageUrl) {
  if (imageUrl == null || imageUrl.isEmpty) {
    // Retorna um widget substituto caso a URL seja nula ou vazia
    return Image.asset("assets/images/kitty.png");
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
