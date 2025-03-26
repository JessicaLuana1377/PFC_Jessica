import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:uuid/uuid.dart';

DateTime data1 = DateTime(2023, 5, 10, 8, 30); // 10 de maio de 2023, 08:30
DateTime data2 = DateTime(2024, 8, 22, 14, 15); // 22 de agosto de 2024, 14:15
DateTime data3 = DateTime(2025, 12, 5, 19, 0); // 5 de dezembro de 2025, 19:00
DateTime data4 = DateTime(2026, 3, 30, 23, 45); // 30 de março de 2026, 23:45
DateTime data5 = DateTime(2027, 7, 18, 6, 10); // 18 de julho de 2027, 06:10

////////////////////////////////////////////////////////////////
// PROJETO 1 ///////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
ReaderModel projeto1 = ReaderModel(
  id: "1",
  name: "Projeto 1",
  type: "Tipo 1",
  inCloud: false,
  createdOn: data1,
);

ExpModel exp1 = ExpModel(
  id: "4",
  name: "Experimento 1",
  projectId: "1",
  type: "Ler",
  createdOn: data1,
);

ValueModel dado1 = ValueModel(
  id: const Uuid().v1(),
  expId: "4",
  time: data1,
  xValue: 0,
  yValue: 10.9,
);

ValueModel dado2 = ValueModel(
  id: const Uuid().v1(),
  expId: "4",
  time: data2,
  xValue: 0,
  yValue: 15.6,
);

ValueModel dado3 = ValueModel(
  id: const Uuid().v1(),
  expId: "4",
  time: data3,
  xValue: 0,
  yValue: 20.4,
);
//////////////////////////////////////////////////////////////////////////////

ExpModel exp2 = ExpModel(
  id: "5",
  name: "Experimento 2",
  projectId: "1",
  type: "Calibração",
  createdOn: data3,
);

ValueModel dado4 = ValueModel(
  id: const Uuid().v1(),
  expId: "5",
  time: data1,
  yValue: 10.9,
  xValue: 1.1,
);

ValueModel dado5 = ValueModel(
  id: const Uuid().v1(),
  expId: "5",
  time: data2,
  yValue: 15.6,
  xValue: 4.7,
);

ValueModel dado6 = ValueModel(
  id: const Uuid().v1(),
  expId: "5",
  time: data3,
  yValue: 20.4,
  xValue: 8.0,
);
//////////////////////////////////////////////////////////////////////////////

ExpModel exp3 = ExpModel(
  id: "6",
  name: "Experimento 3",
  projectId: "1",
  type: "Ler Buffer",
  createdOn: data5,
);

ValueModel dado7 = ValueModel(
  id: const Uuid().v1(),
  expId: "6",
  time: data1,
  xValue: 0,
  yValue: 1.9,
);

ValueModel dado8 = ValueModel(
  id: const Uuid().v1(),
  expId: "6",
  time: data2,
  xValue: 0,
  yValue: 15.6,
);

ValueModel dado9 = ValueModel(
  id: const Uuid().v1(),
  expId: "6",
  time: data3,
  xValue: 0,
  yValue: 27.4,
);

////////////////////////////////////////////////////////////////
// PROJETO 2 ///////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
ReaderModel projeto2 = ReaderModel(
  id: "2",
  name: "Projeto 2",
  type: "Tipo 1",
  inCloud: false,
  createdOn: data2,
);

ExpModel exp4 = ExpModel(
  id: "7",
  name: "Experimento 4",
  projectId: "2",
  type: "Ler",
  createdOn: data3,
);

ValueModel dado10 = ValueModel(
  id: const Uuid().v1(),
  expId: "7",
  time: data1,
  xValue: 0,
  yValue: 19.9,
);

ValueModel dado11 = ValueModel(
  id: const Uuid().v1(),
  expId: "7",
  time: data2,
  xValue: 0,
  yValue: 65.6,
);

ValueModel dado12 = ValueModel(
  id: const Uuid().v1(),
  expId: "7",
  time: data3,
  xValue: 0,
  yValue: 120.4,
);

//////////////////////////////////////////////////////////////////////////////
ExpModel exp5 = ExpModel(
  id: "8",
  name: "Experimento 5",
  projectId: "2",
  type: "Calibração",
  createdOn: data4,
); // nao tem experimentos dentro

////////////////////////////////////////////////////////////////
// PROJETO 3 ///////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
ReaderModel projeto3 = ReaderModel(
  id: "3",
  name: "Projeto 3",
  type: "Tipo 2",
  inCloud: false,
  createdOn: data3,
);

ExpModel exp6 = ExpModel(
  id: "9",
  name: "Experimento 6",
  projectId: "3",
  type: "Ler",
  createdOn: data4,
);

ValueModel dado13 = ValueModel(
  id: const Uuid().v1(),
  expId: "9",
  time: data1,
  xValue: 0,
  yValue: 0.9,
);

ValueModel dado14 = ValueModel(
  id: const Uuid().v1(),
  expId: "9",
  time: data2,
  xValue: 0,
  yValue: 14.6,
);

ValueModel dado15 = ValueModel(
  id: const Uuid().v1(),
  expId: "9",
  time: data3,
  xValue: 0,
  yValue: 29.4,
);

//////////////////////////////////////////////////////////////////////////////
ExpModel exp7 = ExpModel(
  id: "10",
  name: "Experimento 7",
  projectId: "3",
  type: "Ler Buffer",
  createdOn: data5,
);

ValueModel dado16 = ValueModel(
  id: const Uuid().v1(),
  expId: "10",
  time: data1,
  xValue: 0,
  yValue: 101.9,
);

ValueModel dado17 = ValueModel(
  id: const Uuid().v1(),
  expId: "10",
  time: data2,
  xValue: 0,
  yValue: 151.6,
);

ValueModel dado18 = ValueModel(
  id: const Uuid().v1(),
  expId: "10",
  time: data3,
  xValue: 0,
  yValue: 201.4,
);

////////////////////////////////////////////////////////////////
// PROJETO 4 ///////////////////////////////////////////////////
////////////////////////////////////////////////////////////////
ReaderModel projeto4 = ReaderModel(
  id: "30",
  name: "Projeto 4",
  type: "Tipo 3",
  inCloud: false,
  createdOn: data3,
);

List<ReaderModel> projetos = [projeto1, projeto2, projeto3, projeto4];
List<ExpModel> exps = [exp1, exp2, exp3, exp4, exp5, exp6, exp7];
List<ValueModel> dualValuesTeste = [dado4, dado5, dado6];
List<ValueModel> valuesTeste = [
  dado1,
  dado2,
  dado3,
  dado7,
  dado8,
  dado9,
  dado10,
  dado11,
  dado12,
  dado13,
  dado14,
  dado15,
  dado16,
  dado17,
  dado18,
];
