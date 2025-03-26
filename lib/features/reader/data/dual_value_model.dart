import 'package:pfc_app/features/reader/domain/data_value_entity.dart';

class DualValueModel implements DataValueEntity {
  @override
  final String id;
  @override
  final String expId;
  @override
  final DateTime time;
  final double xValue;
  @override
  final double yValue;

  DualValueModel({
    required this.id,
    required this.expId,
    required this.time,
    required this.xValue,
    required this.yValue,
  });

  factory DualValueModel.fromMap(Map<String, dynamic> map) {
    return DualValueModel(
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
