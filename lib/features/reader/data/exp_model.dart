class ExpModel {
  final String id;
  final String name;
  final String projectId;
  final String type;
  String xUnit;
  String yUnit;
  String calibrationId;
  final DateTime createdOn;

  ExpModel({
    required this.id,
    required this.name,
    required this.projectId,
    required this.type,
    required this.createdOn,
    this.calibrationId = "N/I",
    this.xUnit = "N/I",
    this.yUnit = "N/I",
  });

  factory ExpModel.fromMap(Map<String, dynamic> map) {
    DateTime createdOn = DateTime.parse(map['createdOn']);
    return ExpModel(
      id: map['id'],
      name: map['name'],
      projectId: map['projectId'],
      type: map['type'],
      createdOn: createdOn,
      calibrationId: map['calibrationId'],
      xUnit: map['xUnit'],
      yUnit: map['yUnit'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'projectId': projectId,
      'type': type,
      'xUnit': xUnit,
      'yUnit': yUnit,
      'calibrationId': calibrationId,
      'createdOn':
          createdOn.toIso8601String(), // Armazena como string no formato ISO
    };
  }
}
