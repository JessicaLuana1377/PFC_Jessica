// import 'package:flutter/material.dart';
// import 'package:pfc_app/core/settings/constants.dart';
// import 'package:pfc_app/temporario/dados.dart';
// import 'package:pfc_app/temporario/equacao.dart';
// import 'package:pfc_app/temporario/grafico.dart';
// import 'package:pfc_app/temporario/home_page_viewmodel.dart';
//
// class CalibrationPage extends StatefulWidget {
//   const CalibrationPage({super.key});
//
//   @override
//   State<CalibrationPage> createState() => _CalibrationPageState();
// }
//
// class _CalibrationPageState extends State<CalibrationPage> {
//   final viewModel = HomePageViewModel();
//   int _currentIndex = 0;
//   List<Widget> bodyList = [Grafico(), Equacao(), Dados()];
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Calibração"),
//         backgroundColor: Colors.lightGreen,
//         actions: [
//           IconButton(
//               onPressed: () {
//                 viewModel.navigation(routeHomePage);
//               },
//               icon: Icon(Icons.close))
//         ],
//       ),
//       body: bodyList[_currentIndex],
//       // body: Grafico(),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (int newIndex) {
//           setState(() {
//             print(bodyList[1]);
//             _currentIndex = newIndex;
//           });
//         },
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.show_chart),
//             label: "Gráfico",
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.functions),
//             label: "Equação",
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.insert_drive_file),
//             label: "Dados",
//           ),
//         ],
//       ),
//     );
//   }
// }
