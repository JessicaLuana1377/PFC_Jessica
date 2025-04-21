import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';

class ExpHomePageArg {
  final DataSyncService dataSyncService;
  final ProjectsEntity project;

  ExpHomePageArg({required this.project, required this.dataSyncService});
}
