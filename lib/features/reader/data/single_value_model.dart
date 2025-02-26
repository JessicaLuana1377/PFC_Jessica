import 'dart:developer';

import 'package:pfc_app/features/reader/domain/data_value_entity.dart';

class SingleValueModel implements DataValueEntity {
  @override
  final String expId;
  @override
  final DateTime time;
  @override
  final double yValue;
  @override
  final String yUnit;

  SingleValueModel({
    required this.expId,
    required this.time,
    required this.yValue,
    required this.yUnit,
  });

  factory SingleValueModel.fromMap(Map<String, dynamic> map) {
    log("map: $map");
    return SingleValueModel(
      expId: map['expId'],
      time: DateTime.parse(map['time']),
      yValue: double.parse(map['yValue']),
      yUnit: map['yUnit'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'expId': expId,
      'time': time.toIso8601String(),
      'yValue': yValue.toString(),
      'yUnit': yUnit,
    };
  }
}
