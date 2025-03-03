import 'package:flutter/material.dart';

const String appBarTitle = "Calibrador de Sensor";

const double rate = 0.8;

const Color linkColor = Colors.blue;

// Messages
const msgError = "Something went wrong";
const msgErrorEmptyFields = "empty-field";
const msgSureDelete = "Tem certeza que deseja excluir?";
const msgSureDeleteAccount = "Tem certeza que deseja excluir a conta?";
const msgReAutentication = "Para apagar a conta é necessário refazer o login.";
const msgWarning = "Aviso";
const msgConfirmation = "Confirmação";
const titleError = "Erro";

// Wrapper
const String routeWrapper = "/wrapper";
// Pages
const String routeLogInPage = "/login";
const String routeSignUpPage = "/signup";
const String routeForgotPasswordPage = "/forgotpassword";
const String routeVerificationPage = "/verificationpage";
const String routeHomePage = "/homepage";
const String routeExpHomePage = "/experimenthomepage";
const String routeReaderHomePage = "/readerhomepage";
const String routeReaderChartPage = "/readerchartpage";
const String routeReaderTablePage = "/readertablepage";
const String routeCalHomePage = "/calhomepage";
const String routeCalChartPage = "/calchartpage";
const String routeCalTablePage = "/caltablepage";
const String routeScanPage = "/scanpage";

// Buttons
const String okButton = "Ok";
const String cancelButton = "Cancelar";
const String yesButton = "Sim";

// Project types
/* TODO: trocar isso para uma forma mais segura,
    talvez, fazer tudo isso como constante no arquivo de constantes */
const List<String> projectTypes = ["Ler sensor"];

// Experiments types
//TODO: talvez trocar isso
const List<String> readerTypes = ["Ler", "Calibrar", "Ler Buffer"];

// types of calibration
const String linearCal = "Linear";
const String dynamicCal = "Dinâmica";
const String polyCal = "Polinomial";
const String movingAverageCal = "Média Movel";

// const List<String> calibrationTypes = [linearCal, dynamicCal, polyCal, movingAverageCal]

// Default calibration experiments types
const List<String> calibrationDefaultTypes = [
  "Média Movel",
  "Adicionar equação linear",
  "Adicionar equação dinâmica",
];

// strings das tabelas SQL -- titulos
const String projectsTable = "projects";
const String expTable = "experiments";
const String singleDataTable = "singleData";
const String dualDataTable = "dualData";
const String stringDataTable = "stringData";
const String calibrationDalaTable = "calibrationData";

// strings das tabelas SQL -- colunas
const String idCol = "id";
const String nameCol = "name";
const String typeCol = "type";
const String inCLoudCol = "inCLoud";
const String createdOnCol = "createdOn";
const String projectIdCol = "projectId";
const String expIdCol = "expId";
const String timeCol = "time";
const String xValueCol = "xValue";
const String yValueCol = "yValue";
const String xUnitCol = "xUnit";
const String yUnitCol = "yUnit";
const String xLabelCol = "xLavel";
const String yLabelCol = "yLaber";
const String titleCol = "title";
const String gainCol = "gain";
const String biasCol = "bias";
const String windowLengthCol = "windowLength";
const String tauCol = "tauCol";

// BLE messages
const String permissionError =
    'Este aplicativo requer permissões específicas para '
    'funcionar corretamente. Por favor, conceda as permissões para'
    ' garantir o funcionamento adequado.';
const String bluetoothOFF =
    'Para escanear, é necessário ativar o Bluetooth do seu '
    'dispositivo. Por favor, ligue o Bluetooth e tente novamente.';
const String unsupportedBLE =
    'Este dispositivo não suporta Bluetooth Low Energy.';
const String locationDisabled =
    'Serviços de localização estão desativados. '
    'Ative-os para escanear dispositivos.';
const String unknownError =
    'Erro desconhecido, reinicie o aplicativo. Se o problema '
    'persistir, reinstale.';
const String noDeviceConnected =
    "Para iniciar a leitura, conecte em algum dispositivo";
const String msgDeviceConnected = 'Dispositivo conectado.';
const String deviceDisconnected = 'Dispositivo desconectado.';
const String serviceNotFound = 'Serviço não encontrado';
const String characteristicNotFound = 'Caracteristica não encontrada';
const String characteristicNotReadable = 'Caracteristica não permite leitura';
const String characteristicNotWritable = 'Caracteristica não permite escrita';

// Ble conection status
const String bleConnected = "Conectado";
const String bleDisconnected = "Desconectado";
