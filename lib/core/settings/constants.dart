import 'package:flutter/material.dart';

const String appBarTitle = "Calibrador de Sensor";

const Color linkColor = Colors.blue;

// Messages
const msgError = "Something went wrong";
const msgErrorEmptyFields = "empty-field";
const msgSureDelete = "Tem certeza que deseja excluir?";

// Wrapper
const String routeWrapper = "/wrapper";
// Pages
const String routeLogInPage = "/login";
const String routeSignUpPage = "/signup";
const String routeForgotPasswordPage = "/forgotpassword";
const String routeVerificationPage = "/verificationpage";
const String routeHomePage = "/homepage";
const String routeCalibration = "/calibrationpage";

// Buttons
const String ok = "Ok";
const String cancel = "Cancelar";

// Project types
/* TODO: trocar isso para uma forma mais segura,
    talvez, fazer tudo isso como constante no arquivo de constantes */
const List<String> types = ["Leitura"];

const List<String> readFuncionalities = [
  "Sincronização de clock",
  "Calibração",
  "Leitura de Buffer"
];

const List<List<String>> allFuncionalities = [readFuncionalities];
// const List<List<String>> allFuncionalities = [
//   ["Sincronização de clock", "Calibração", "Leitura de Buffer"],
//   ["Um", "Dois", "Tres", "Quatro"]
// ];
