class ExpModel {
  final String id;
  final String name;
  final String projectId;
  final String type;
  final DateTime createdOn;

  ExpModel({
    required this.id,
    required this.name,
    required this.projectId,
    required this.type,
    required this.createdOn,
  });

  factory ExpModel.fromMap(Map<String, dynamic> map) {
    DateTime createdOn = DateTime.parse(map['createdOn']);
    return ExpModel(
      id: map['id'],
      name: map['name'],
      projectId: map['projectId'],
      type: map['type'],
      createdOn: createdOn,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'projectId': projectId,
      'type': type,
      'createdOn':
          createdOn.toIso8601String(), // Armazena como string no formato ISO
    };
  }
}
