import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/reader/data/exp_model.dart';

class ReaderExpsArgs {
  final ExpModel exp;
  final DataSyncService dataSyncService;

  ReaderExpsArgs(this.exp, this.dataSyncService);
}
