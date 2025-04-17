import 'package:pfc_app/features/home/data/reader_model.dart';

abstract class ProjectsEntity {
  late String id;
  late String name;
  late String type;
  late bool inCloud;
  late DateTime createdOn;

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
