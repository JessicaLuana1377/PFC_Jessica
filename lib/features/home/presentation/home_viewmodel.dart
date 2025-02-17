import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:pfc_app/core/utils/build_image.dart';
import 'package:pfc_app/features/auth/data/repository_impl.dart';
import 'package:pfc_app/features/auth/domain/user_entity.dart';
import 'package:pfc_app/features/home/data/reader_class.dart';
import 'package:pfc_app/features/home/domain/classes_entity.dart';
import 'package:pfc_app/navigation/navigator_service.dart';

class HomePageViewModel extends ChangeNotifier {
  final AuthRepositoryImpl _auth;
  final NavigatorService navigator;

  late final TextEditingController controller;

  HomePageViewModel(this._auth, this.navigator) {
    controller = TextEditingController();

    localClassList.add(test);
  }

  ///////////////////////////////////////////////////// TODO: apagar isso ai
  ReaderClass test = ReaderClass(
    id: "id",
    name: "name",
    type: "type",
    inCloud: false,
    haveClockSync: false,
    haveCalibration: false,
    haveBufferRead: false,
  );

  final List<ClassesEntity> localClassList = [];
  final List<ClassesEntity> remoteClassList = [];

  UserEntity? get currentUser => _auth.user;

  void remoteAdd(ClassesEntity item) {
    remoteClassList.add(item);
    notifyListeners();
  }

  void localAdd(ClassesEntity item) {
    log("localAdd", name: "HomeViewModel");
    localClassList.add(item);
    notifyListeners();
  }

  void remove(ClassesEntity item) {
    if (remoteClassList.any((test) => test == item)) {
      remoteRemove(item);
    }
    if (localClassList.any((test) => test == item)) {
      localRemove(item);
    }
  }

  void remoteRemove(ClassesEntity item) {
    remoteClassList.remove(item);
    notifyListeners();
    // TODO: adicionar caso que nenhum exista
  }

  void localRemove(ClassesEntity item) {
    localClassList.remove(item);
    notifyListeners();
    // TODO: adicionar caso nenhum exista
  }

  void addNewProject() {
    late ClassesEntity data = ReaderClass(
      id: "",
      name: "",
      type: "",
      inCloud: false,
      haveClockSync: false,
      haveCalibration: false,
      haveBufferRead: false,
    );

    navigator.showAddProjectPopUp(controller, _auth.generateUUID(), localAdd);
  }

  Widget styledDrawer(Function() logOut, Function() deleteAccount,
      String? imageURL, String? name) {
    return Drawer(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(children: [
          const Text(
            "Menu",
            style: TextStyle(
              fontSize: 30.0,
              fontWeight: FontWeight.bold,
            ),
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
            onPressed: logOut,
            child: const Text("LogOut"),
          ),
          const SizedBox(height: 1.0),
          ElevatedButton(
            onPressed: deleteAccount,
            child: const Text("Apagar conta"),
          ),
        ]),
      ),
    );
  }
}
