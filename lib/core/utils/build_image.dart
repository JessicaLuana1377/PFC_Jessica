import 'package:flutter/material.dart';

Widget buildImage({String? imageURL, String? imageAsset}) {
  bool noImageUrl = imageURL == null || imageURL.isEmpty;
  bool noImageAsset = imageAsset == null || imageAsset.isEmpty;

  if (noImageAsset && noImageUrl) {
    // Retorna um widget substituto caso a URL seja nula ou vazia
    return Image.asset("assets/images/noImageNoBack.png");
  }

  if (!noImageAsset) {
    return Image.asset(imageAsset);
  }

  // Retorna a imagem a partir da URL
  return Image.network(
    imageURL!,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return const Icon(
          Icons.error); // Mostra um ícone de erro caso a imagem falhe
    },
  );
}
