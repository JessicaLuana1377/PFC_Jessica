import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/settings/constants/buttons.dart';
import 'package:pfc_app/core/settings/constants/messages.dart';
import 'package:pfc_app/core/settings/constants/project_types.dart';
import 'package:pfc_app/core/settings/constants/routes.dart';
import 'package:pfc_app/core/settings/constants/sql_constants.dart';
import 'package:pfc_app/core/utils/build_image.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:pfc_app/features/database/db_manipulator.dart';
import 'package:pfc_app/features/home/data/reader_model.dart';
import 'package:pfc_app/features/home/domain/projects_entity.dart';
import 'package:pfc_app/navigation/navigator_service.dart';
import 'package:pfc_app/temporario.dart';
import 'package:uuid/uuid.dart';

class HomePageViewModel extends ChangeNotifier {
  final AuthRepositoryImpl _auth;
  final NavigatorService navigator;
  final AuthViewModel _authViewModel;
  final DBManipulator _db;

  late final TextEditingController controller;

  HomePageViewModel(this._auth, this.navigator, this._authViewModel, this._db) {
    controller = TextEditingController();

    fetchDataFromDatabase();
    // _db.addListener(onDbNotifier);
  }

  final List<ProjectsEntity> localProjectList = [];
  final List<ProjectsEntity> remoteProjectList = [];

  UserEntity? get currentUser => _auth.user;

  @override
  void dispose() {
    log("Destrutor HomePageViewModel");
    // _db.removeListener(onDbNotifier);
    super.dispose();
  }

  // void onDbNotifier() {
  //   // log("onDbNotifier");
  //   localProjectList.clear();
  //   fetchDataFromDatabase();
  // }

  void addToCloud() {
    //TODO: fazer a função que coloca na nuvem
  }

  void remoteAdd(ProjectsEntity item) {
    remoteProjectList.add(item);
    notifyListeners();
  }

  void localAdd(ProjectsEntity item) {
    log("localAdd", name: "HomeViewModel");
    localProjectList.add(item);
    notifyListeners();
  }

  Future<void> remove(ProjectsEntity item) async {
    bool result = await navigator.showWarningPopUp(
      msgSureDelete,
      msgConfirmation,
      firstButton: yesButton,
    );

    log(result.toString());
    if (result == false) return;

    if (remoteProjectList.any((test) => test == item)) {
      remoteRemove(item);
    }
    if (localProjectList.any((test) => test == item)) {
      localRemove(item);
    }
  }

  void remoteRemove(ProjectsEntity item) {
    remoteProjectList.remove(item);
    notifyListeners();
    // TODO: adicionar caso que nenhum exista
  }

  void localRemove(ProjectsEntity item) {
    localProjectList.remove(item);
    notifyListeners();
    _db.removeProject(item.id);
    // TODO: adicionar caso nenhum exista
  }

  Future<void> addNewProject() async {
    String? type = await navigator.showAddProjectPopUp(
      controller,
      projectTypes,
    );
    if (type == null) return;
    String id = const Uuid().v1();

    ReaderModel temp = ReaderModel(
      id: id,
      name: controller.text,
      type: type,
      inCloud: false,
      createdOn: DateTime.now(),
    );

    controller.clear();

    localAdd(temp);

    await _db.insertData(projectsTable, temp.toMap());
  }

  Future<void> deleteAccount() async {
    bool result = await navigator.showWarningPopUp(
      msgSureDeleteAccount,
      msgConfirmation,
      firstButton: yesButton,
    );
    if (result == true) {
      _authViewModel.deleteCurrentAccount();
    }
  }

  void goTo(ProjectsEntity selectedProject) {
    navigator.navigateToPushNamedWithArgs(routeExpHomePage, selectedProject);
  }

  Future<void> fetchDataFromDatabase() async {
    final List<Map<String, dynamic>>? maps = await _db.getProjects();
    if (maps == null) {
      return;
    }

    localProjectList.clear();
    localProjectList.addAll(
      maps.map((map) => ProjectsEntity.fromMap(map)).toList(),
    );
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
