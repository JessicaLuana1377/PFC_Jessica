// import 'package:share_plus/share_plus.dart';
//
// class ShareService {
//   Future<void> compartilharArquivo(String filePath) async {
//     // Compartilhar o arquivo com o WhatsApp ou outros aplicativos
//     Share.shareFiles([filePath], text: 'Aqui está o arquivo CSV!');
//   }
//
//   Future<void> salvarECadastrarParaCompartilhar(List<MeuObjeto> lista) async {
//     // Obter o diretório de documentos no iOS (ou Android)
//     final directory = await getApplicationDocumentsDirectory();
//
//     // Converter a lista de objetos em CSV
//     List<List<dynamic>> csvData = [
//       ['Nome', 'Idade', 'Ativo'], // Cabeçalho do CSV
//       ...lista.map((obj) => obj.toCsv()), // Dados da lista
//     ];
//
//     // Converter para uma string CSV
//     String csvString = const ListToCsvConverter().convert(csvData);
//
//     // Salvar o arquivo CSV no diretório de documentos
//     final file = File('${directory.path}/meuarquivo.csv');
//     await file.writeAsString(csvString);
//
//     print('Arquivo CSV salvo em: ${file.path}');
//
//     // Compartilhar o arquivo com o WhatsApp ou outros aplicativos
//     Share.shareFiles([file.path], text: 'Aqui está o arquivo CSV!');
//   }
// }
