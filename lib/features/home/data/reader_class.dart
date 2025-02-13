import 'package:pfc_app/features/home/domain/classes_entity.dart';

class ReaderClass implements ClassesEntity {
  late final String _id;
  late final String _name;
  late final String _type;
  late final bool _inCloud;
  late final bool _haveClockSync;
  late final bool _haveCalibration;
  late final bool _haveBufferRead;

  ReaderClass({
    required String id,
    required String name,
    required String type,
    required bool inCloud,
    required bool haveClockSync,
    required bool haveCalibration,
    required bool haveBufferRead,
  }) {
    _id = id;
    _name = name;
    _type = type;
    _inCloud = inCloud;
    _haveClockSync = haveClockSync;
    _haveCalibration = haveCalibration;
    _haveBufferRead = haveBufferRead;
  }

  @override
  String get id => _id;

  @override
  bool get inCloud => _inCloud;

  @override
  String get name => _name;

  @override
  String get type => _type;

  bool get haveClockSync => _haveClockSync;
  bool get haveCalibration => _haveCalibration;
  bool get haveBufferRead => _haveBufferRead;
}
