import 'package:pfc_app/features/home/data/reader_model.dart';

abstract class ProjectsEntity {
  String get id;
  String get name;
  String get type;
  bool get inCloud;
  DateTime get createdOn;

  Map<String, dynamic> toMap();
  factory ProjectsEntity.fromMap(Map<String, dynamic> map) {
    String type = map['type'];
    switch (type) {
      case "Leitura":
        return ReaderModel.fromMap(map);
      default:
      //TODO: fazer algo aqui
        return ReaderModel.fromMap(map);
    }
  }
}
