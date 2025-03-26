import 'dart:developer';

import 'package:pfc_app/features/reader/domain/data_value_entity.dart';

class SingleValueModel implements DataValueEntity {
  @override
  final String id;
  @override
  final String expId;
  @override
  final DateTime time;
  @override
  final double yValue;

  SingleValueModel({
    required this.id,
    required this.expId,
    required this.time,
    required this.yValue,
  });

  factory SingleValueModel.fromMap(Map<String, dynamic> map) {
    log("map: $map");
    return SingleValueModel(
      id: map['id'],
      expId: map['expId'],
      time: DateTime.parse(map['time']),
      yValue: double.parse(map['yValue']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expId': expId,
      'time': time.toIso8601String(),
      'yValue': yValue.toString(),
    };
  }
}
