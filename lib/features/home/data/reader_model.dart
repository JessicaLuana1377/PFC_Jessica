import 'package:pfc_app/features/home/domain/projects_entity.dart';

class ReaderModel implements ProjectsEntity {
  @override
  final String id;
  @override
  final String name;
  @override
  final String type;
  @override
  final bool inCloud;
  @override
  final DateTime createdOn;

  ReaderModel({
    required this.id,
    required this.name,
    required this.type,
    required this.inCloud,
    required this.createdOn,
  });

  factory ReaderModel.fromMap(Map<String, dynamic> map) {
    return ReaderModel(
      id: map['id'],
      name: map['name'],
      type: map['type'],
      inCloud: map['inCloud'] == 1,
      // Convertendo de int para bool
      createdOn: DateTime.parse(map['createdOn']),
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'inCloud': inCloud ? 1 : 0, // Convertendo de bool para int
      'createdOn': createdOn.toIso8601String(),
    };
  }
}
