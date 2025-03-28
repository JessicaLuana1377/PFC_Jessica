import 'package:pfc_app/features/reader/domain/data_value_entity.dart';

class ValueModel implements DataValueEntity {
  @override
  String id;
  @override
  String expId;
  @override
  DateTime time;
  double xValue;
  @override
  double yValue;

  ValueModel({
    required this.id,
    required this.expId,
    required this.time,
    required this.xValue,
    required this.yValue,
  });

  factory ValueModel.fromMap(Map<String, dynamic> map) {
    return ValueModel(
      id: map['id'],
      expId: map['expId'],
      time: DateTime.parse(map['time']),
      xValue: double.parse(map['xValue']),
      yValue: double.parse(map['yValue']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expId': expId,
      'time': time.toIso8601String(),
      'xValue': xValue.toString(),
      'yValue': yValue.toString(),
    };
  }
}
