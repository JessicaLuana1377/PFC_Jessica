import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/reader/data/dual_value_model.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';
import 'package:pfc_app/features/reader/data/single_value_model.dart';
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

SingleValueModel dado1 = SingleValueModel(
  id: Uuid().v1(),
  expId: "4",
  time: data1,
  yValue: 10.9,
);

SingleValueModel dado2 = SingleValueModel(
  id: Uuid().v1(),
  expId: "4",
  time: data2,
  yValue: 15.6,
);

SingleValueModel dado3 = SingleValueModel(
  id: Uuid().v1(),
  expId: "4",
  time: data3,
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

DualValueModel dado4 = DualValueModel(
  id: Uuid().v1(),
  expId: "5",
  time: data1,
  yValue: 10.9,
  xValue: 1.1,
);

DualValueModel dado5 = DualValueModel(
  id: Uuid().v1(),
  expId: "5",
  time: data2,
  yValue: 15.6,
  xValue: 4.7,
);

DualValueModel dado6 = DualValueModel(
  id: Uuid().v1(),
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

SingleValueModel dado7 = SingleValueModel(
  id: Uuid().v1(),
  expId: "6",
  time: data1,
  yValue: 1.9,
);

SingleValueModel dado8 = SingleValueModel(
  id: Uuid().v1(),
  expId: "6",
  time: data2,
  yValue: 15.6,
);

SingleValueModel dado9 = SingleValueModel(
  id: Uuid().v1(),
  expId: "6",
  time: data3,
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

SingleValueModel dado10 = SingleValueModel(
  id: Uuid().v1(),
  expId: "7",
  time: data1,
  yValue: 19.9,
);

SingleValueModel dado11 = SingleValueModel(
  id: Uuid().v1(),
  expId: "7",
  time: data2,
  yValue: 65.6,
);

SingleValueModel dado12 = SingleValueModel(
  id: Uuid().v1(),
  expId: "7",
  time: data3,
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

SingleValueModel dado13 = SingleValueModel(
  id: Uuid().v1(),
  expId: "9",
  time: data1,
  yValue: 0.9,
);

SingleValueModel dado14 = SingleValueModel(
  id: Uuid().v1(),
  expId: "9",
  time: data2,
  yValue: 14.6,
);

SingleValueModel dado15 = SingleValueModel(
  id: Uuid().v1(),
  expId: "9",
  time: data3,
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

SingleValueModel dado16 = SingleValueModel(
  id: Uuid().v1(),
  expId: "10",
  time: data1,
  yValue: 101.9,
);

SingleValueModel dado17 = SingleValueModel(
  id: Uuid().v1(),
  expId: "10",
  time: data2,
  yValue: 151.6,
);

SingleValueModel dado18 = SingleValueModel(
  id: Uuid().v1(),
  expId: "10",
  time: data3,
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
List<DualValueModel> dualValuesTeste = [dado4, dado5, dado6];
List<SingleValueModel> singleValuesTeste = [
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
