import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/buttons.dart';
import 'package:pfc_app/core/settings/constants/messages.dart';
import 'package:pfc_app/core/settings/constants/project_types.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/core/utils/build_image.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:pfc_app/features/cloud/data_sync_service.dart';
import 'package:pfc_app/features/cloud/project_sync_listener.dart';
import 'package:pfc_app/features/cloud/project_sync_service.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';
import 'package:pfc_app/navigation/exp_home_page_arg.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/temporario.dart';
import 'package:uuid/uuid.dart';

class HomePageViewModel extends ChangeNotifier {
  final AuthRepositoryImpl _auth;
  final NavigatorService navigator;
  final AuthViewModel _authViewModel;
  final DBManipulator _db;
  final ProjectSyncService cloud;

  final FirebaseFirestore _firestore;
  late final TextEditingController name;
  late final TextEditingController idDownload;

  final List<ProjectsEntity> localProjectList = [];

  HomePageViewModel(
    this._auth,
    this.navigator,
    this._authViewModel,
    this._db,
    this._firestore, {
    required this.cloud,
  }) {
    name = TextEditingController();
    idDownload = TextEditingController();

    fetchDataFromDatabase();
  }
  final List<ProjectSyncListener> projectListeners = [];

  UserEntity? get currentUser => _auth.user;

  @override
  void dispose() {
    name.dispose();
    idDownload.dispose();
    for (var project in projectListeners) {
      project.dispose();
    }
    super.dispose();
  }

  void atualizar() {
    //TODO: apagar
    fetchDataFromDatabase();
    notifyListeners();
  }

  void startListeners() {
    for (var listener in projectListeners) {
      listener.dispose();
    }

    for (var project in localProjectList) {
      if (project.inCloud) {
        ProjectSyncListener projectListener = ProjectSyncListener(
          db: _db,
          projectId: project.id,
          firestore: _firestore,
          uid: _auth.uid,
        );
        projectListeners.add(projectListener);
      }
    }
  }

  Future<void> downloadFromCloud() async {
    if (idDownload.text.isNotEmpty) {
      int result = await cloud.downloadProjectFromCloud(idDownload.text);
      if (result > 0) {
        navigator.showErrorPopUp(cloud.getDownloadMsg(result), titleError);
      } else {
        fetchDataFromDatabase();
      }
    }
    idDownload.clear();
  }

  Future<void> addToCloud(ProjectsEntity item) async {
    int ans = await cloud.uploadProjectToCloud(item.id);
    if (ans > 0) {
      navigator.showErrorPopUp(cloud.getUploadMsg(ans), titleError);
    } else {
      item.inCloud = true;
      _db.updateData(projectsTable, item.toMap());
      fetchDataFromDatabase();
    }
  }

  Future<void> remove(ProjectsEntity item) async {
    bool result = await navigator.showWarningPopUp(
      msgSureDelete,
      msgConfirmation,
      firstButton: yesButton,
    );

    log(result.toString());
    if (result == false) return;

    if (item.inCloud) {
      int ans = await cloud.removeProjectFromCloud(item.id);
      if (ans > 0) {
        navigator.showErrorPopUp(cloud.getRemoveMsg(ans), titleError);
        return;
      }
    }
    await _db.removeProject(item.id);
    await fetchDataFromDatabase();
  }

  Future<void> showPopUpDownloadProject() async {
    String? id = await navigator.showDownloadProjectPopUp(idDownload);
    if (id == null) return;
    downloadFromCloud();
  }

  Future<void> addNewProject() async {
    String? type = await navigator.showAddProjectPopUp(name, projectTypes);
    if (type == null) return;
    String id = const Uuid().v1();

    ReaderModel temp = ReaderModel(
      id: id,
      name: name.text,
      type: type,
      inCloud: false,
      createdOn: DateTime.now(),
    );

    name.clear();

    await _db.insertData(projectsTable, temp.toMap());
    fetchDataFromDatabase();
  }

  Future<void> deleteAccount() async {
    bool result = await navigator.showWarningPopUp(
      msgSureDeleteAccount,
      msgConfirmation,
      firstButton: yesButton,
    );
    if (result == true) {
      for (final project in localProjectList) {
        if (project.inCloud) {
          cloud.removeProjectFromCloud(project.id);
        }
      }
      _db.removeAll();
      _authViewModel.deleteCurrentAccount();
    }
  }

  void goTo(ProjectsEntity selectedProject) {
    DataSyncService dataSyncService = DataSyncService(
      _db,
      _firestore,
      selectedProject.id,
      "",
    );
    ExpHomePageArg args = ExpHomePageArg(
      project: selectedProject,
      dataSyncService: dataSyncService,
    );
    navigator.navigateToPushNamedWithArgs(routeExpHomePage, args);
  }

  Future<void> fetchDataFromDatabase() async {
    localProjectList.clear();

    final List<Map<String, dynamic>>? maps = await _db.getProjects();
    if (maps == null) {
      notifyListeners();
      return;
    }

    localProjectList.addAll(
      maps.map((map) => ProjectsEntity.fromMap(map)).toList(),
    );

    startListeners();
    notifyListeners();
  }

  Future<void> addAll() async {
    // TODO: remover esta função
    for (int i = 0; i < projetos.length; i++) {
      await _db.insertData(projectsTable, projetos[i].toMap());
    }
    for (int i = 0; i < exps.length; i++) {
      await _db.insertData(expTable, exps[i].toMap());
    }
    log("addAll");
    for (int i = 0; i < valuesTeste.length; i++) {
      await _db.insertData(dataTable, valuesTeste[i].toMap());
    }
    for (int i = 0; i < dualValuesTeste.length; i++) {
      await _db.insertData(dataTable, dualValuesTeste[i].toMap());
    }
  }

  Widget styledDrawer(String? imageURL, String? name) {
    return Drawer(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          children: [
            const Text(
              "Menu",
              style: TextStyle(fontSize: 30.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10.0),
            buildImage(imageURL: _auth.user!.photo),
            const SizedBox(height: 20.0),
            Text(
              name ?? "Sem nome",
              style: const TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 50.0),
            ElevatedButton(
              onPressed: _authViewModel.logOut,
              child: const Text("LogOut"),
            ),
            const SizedBox(height: 1.0),
            ElevatedButton(
              onPressed: deleteAccount,
              child: const Text("Apagar conta"),
            ),
          ],
        ),
      ),
    );
  }
}
