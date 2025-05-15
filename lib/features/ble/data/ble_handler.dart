import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pfc_app/core/settings/constants/ble_constants.dart';
import 'package:pfc_app/core/utils/result.dart' as r;
import 'package:pfc_app/features/reader/domain/buffered_data.dart';

class BleHandler extends ChangeNotifier {
  final FlutterReactiveBle _ble;

  late final Stream<DiscoveredDevice> _scanStream;

  // Variaveis de conexão
  DiscoveredDevice? _deviceConnected;
  final List<DiscoveredDevice> discoveredDevices = [];
  bool enableUnknownDevices = false;
  String _connectionStatus = bleDisconnected;

  bool isReading = false;

  //Construtor
  BleHandler(this._ble) {
    _scanStream = _ble.scanForDevices(withServices: []).asBroadcastStream();
  }

  // Funções getters
  String get connectionStatus => _connectionStatus;
  DiscoveredDevice? get deviceConnected => _deviceConnected;

  Future<int> checkBluetoothStatus() async {
    final completer = Completer<int>();
    final subscription = _ble.statusStream.listen((status) {
      switch (status) {
        case BleStatus.ready:
          completer.complete(0);
          break;
        case BleStatus.unauthorized:
          completer.complete(1);
          break;
        case BleStatus.poweredOff:
          completer.complete(2);
          break;
        case BleStatus.unsupported:
          completer.complete(3);
          break;
        case BleStatus.locationServicesDisabled:
          completer.complete(4);
          break;
        case BleStatus.unknown:
          completer.complete(5);
          break;
      }
    });
    final result = await completer.future;
    subscription.cancel();

    //log("checkBluetoothStatus - result: $result", name: "BLE");

    return result;
  }

  Future<bool> requestPermissions() async {
    bool scan = await Permission.bluetoothScan.request().isGranted;
    bool location = await Permission.location.request().isGranted;
    bool conect = await Permission.bluetoothConnect.request().isGranted;

    // log(
    //   "requestPermissions - result ${scan && location && conect}",
    //   name: "BLE",
    // );

    return scan && location && conect;
  }

  Future<bool> startScan() async {
    //log("startScan()", name: "BLE");

    late StreamSubscription<DiscoveredDevice> scanStreamSubscription;

    discoveredDevices.clear();
    final completer = Completer<bool>();

    Timer(const Duration(seconds: 15), () {
      // Cancelar o stream após 15 segundos
      scanStreamSubscription.cancel();
      if (discoveredDevices.isEmpty) {
        completer.complete(false);
      } else {
        completer.complete(true);
      }
    });

    scanStreamSubscription = _scanStream.listen((device) {
      if (device.name.isEmpty && !enableUnknownDevices) return;
      if (discoveredDevices.any((oldDevice) => device.id == oldDevice.id)) {
        return;
      }
      discoveredDevices.add(device);
      notifyListeners();
      //log('scan add ${device.id}', name: "BLE");
    });

    final result = await completer.future;
    return result;
  }

  Future<bool> connectToDevice(String id) async {
    try {
      // Cria um Completer para aguardar o resultado da conexão
      final completer = Completer<int>();
      // Escuta o estado da conexão
      _ble
          .connectToDevice(id: id)
          .listen(
            (connectionState) {
              switch (connectionState.connectionState) {
                case DeviceConnectionState.connected:
                  // log(
                  //   'Conexão bem-sucedida com o dispositivo $id',
                  //   name: "BLE",
                  // );
                  _deviceConnected = discoveredDevices.firstWhere(
                    (device) => device.id == id,
                  );
                  _connectionStatus = bleConnected;
                  notifyListeners();

                  completer.complete(0); // Retorna 0 em caso de sucesso
                  break;
                case DeviceConnectionState.disconnected:
                  // log(
                  //   'Dispositivo desconectado ou conexão falhou: $id',
                  //   name: "BLE",
                  // );
                  _connectionStatus = bleDisconnected;
                  _deviceConnected = null;
                  notifyListeners();

                  completer.complete(1); // Retorna 1 em caso de desconexão
                  break;
                default:
                  break; // Ignora os estados intermediários (connecting, disconnecting)
              }
            },
            onError: (error) {
              //log('Erro ao conectar ao dispositivo $id: $error', name: "BLE");
              completer.complete(1); // Retorna 1 em caso de erro
            },
          );

      // Aguarda o resultado do Completer
      final result = await completer.future;
      return result == 0;
    } catch (e) {
      //log('Erro inesperado: $e', name: "BLE");
      return false; // Retorna 1 em caso de exceção inesperada
    }
  }

  // Função para ler uma característica BLE
  Future<r.Result<String, String>> readCharacteristic(
    String deviceId,
    String serviceUuidString,
    String characteristicUuidString,
  ) async {
    try {
      //log("readcharacteristic", name: "BLE");
      // Verifica as propriedades da característica
      Uuid serviceUuid = Uuid.parse(serviceUuidString);
      Uuid characteristicUuid = Uuid.parse(characteristicUuidString);

      await _ble.discoverAllServices(deviceId);
      final services = await _ble.getDiscoveredServices(deviceId);
      for (var service in services) {
        if (service.id == serviceUuid) {
          for (var characteristic in service.characteristics) {
            if (characteristic.id == characteristicUuid &&
                characteristic.isReadable) {
              final characteristic = QualifiedCharacteristic(
                serviceId: service.id,
                characteristicId: characteristicUuid,
                deviceId: deviceId,
              );
              final response = await _ble.readCharacteristic(characteristic);
              //log("Resposta do read: ${response.toString()}", name: "BLE");
              return r.Success(String.fromCharCodes(response));
            } else if (characteristic.id == characteristicUuid) {
              return r.Failure(getRWMsg(3));
            }
          }
        }
      }
      if (!services.any((service) => service.id == serviceUuid)) {
        return r.Failure(getRWMsg(5));
      }
      return r.Failure(getRWMsg(2));
    } catch (e) {
      throw Exception("Erro ao ler característica: $e");
    }
  }

  // Função para ler uma característica BLE
  Future<r.Result<List<BufferedData>, String>> readBufferCharacteristic(
    String deviceId,
    String serviceUuidString,
    String characteristicUuidString,
  ) async {
    try {
      //log("readcharacteristic", name: "BLE");
      // Verifica as propriedades da característica
      Uuid serviceUuid = Uuid.parse(serviceUuidString);
      Uuid characteristicUuid = Uuid.parse(characteristicUuidString);

      await _ble.discoverAllServices(deviceId);
      final services = await _ble.getDiscoveredServices(deviceId);
      for (var service in services) {
        if (service.id == serviceUuid) {
          for (var characteristic in service.characteristics) {
            if (characteristic.id == characteristicUuid &&
                characteristic.isReadable) {
              final characteristic = QualifiedCharacteristic(
                serviceId: service.id,
                characteristicId: characteristicUuid,
                deviceId: deviceId,
              );

              List<BufferedData> data = [];
              List<int> response = await _ble.readCharacteristic(
                characteristic,
              );

              while (response.isNotEmpty) {
                try {
                  final bufferedData = await convertToBufferData(
                    data: response,
                  );
                  data.addAll(bufferedData);
                } catch (e) {
                  // return r.Failure(corruptedData);
                  log(e.toString(), name: "Leituuuuuuuuuuuta");
                  return r.Failure(e.toString());
                }
                response = await _ble.readCharacteristic(characteristic);
              }

              //log("Resposta do read: ${response.toString()}", name: "BLE");
              return r.Success(data);
            } else if (characteristic.id == characteristicUuid) {
              return r.Failure(getRWMsg(3));
            }
          }
        }
      }
      if (!services.any((service) => service.id == serviceUuid)) {
        return r.Failure(getRWMsg(5));
      }
      return r.Failure(getRWMsg(2));
    } catch (e) {
      throw Exception("Erro ao ler característica: $e");
    }
  }

  Future<r.Result<String, String>> writeCharacteristic(
    String deviceId,
    String serviceUuidString,
    String characteristicUuidString,
    String msg,
  ) async {
    try {
      Uuid serviceUuid = Uuid.parse(serviceUuidString);
      Uuid characteristicUuid = Uuid.parse(characteristicUuidString);
      // Verifica as propriedades da característica
      await _ble.discoverAllServices(deviceId);
      final services = await _ble.getDiscoveredServices(deviceId);

      for (var service in services) {
        if (service.id == serviceUuid) {
          for (var characteristic in service.characteristics) {
            if (characteristic.id == characteristicUuid &&
                characteristic.isWritableWithResponse) {
              final characteristic = QualifiedCharacteristic(
                serviceId: service.id,
                characteristicId: characteristicUuid,
                deviceId: deviceId,
              );

              log("escrevendo a mensagem", name: "bleHandler - write");
              await _ble.writeCharacteristicWithResponse(
                characteristic,
                value: msg.codeUnits,
              );
              return r.Success("Success");
            } else if (characteristic.id == characteristicUuid) {
              return r.Failure(getRWMsg(4));
            }
          }
        }
      }

      if (!services.any((service) => service.id == serviceUuid)) {
        return r.Failure(getRWMsg(1));
      }
      return r.Failure(getRWMsg(2));
    } catch (e) {
      throw Exception("Erro ao escrever característica: $e");
    }
  }

  String getStatusMsg(int num) {
    switch (num) {
      case 1:
        return permissionError;
      case 2:
        return bluetoothOFF;
      case 3:
        return unsupportedBLE;
      case 4:
        return locationDisabled;
      case 5:
        return unknownError;
      default:
        return unknownError;
    }
  }

  String getConnectionMsg(int num) {
    if (num == 0) {
      return msgDeviceConnected;
    } else {
      return deviceDisconnected;
    }
  }

  String getRWMsg(int num) {
    switch (num) {
      case 1:
        return serviceNotFound;
      case 2:
        return characteristicNotFound;
      case 3:
        return characteristicNotReadable;
      case 4:
        return characteristicNotWritable;
      default:
        return "Error";
    }
  }

  Future<List<BufferedData>> convertToBufferData({
    required List<int> data,
  }) async {
    if (data.isEmpty) {
      // Nenhum dado no buffer
      return [];
    }

    const int entrySize = 8; // 4 bytes float + 4 bytes timestamp
    // if (data.length % entrySize != 0) {
    //   throw Exception(corruptedData);
    // }

    List<BufferedData> buffer = [];

    for (int i = 0; i < data.length; i += entrySize) {
      final valueBytes = data.sublist(i, i + 4);
      final timestampBytes = data.sublist(i + 4, i + 8);

      final value = _bytesToFloat32(valueBytes);
      final timestamp = _bytesToInt32(timestampBytes);

      buffer.add(BufferedData(value, timestamp));
    }

    return buffer;
  }

  double _bytesToFloat32(List<int> bytes) {
    final byteData = ByteData.sublistView(Uint8List.fromList(bytes));
    return byteData.getFloat32(
      0,
      Endian.little,
    ); // use big se ESP usar big endian
  }

  int _bytesToInt32(List<int> bytes) {
    final byteData = ByteData.sublistView(Uint8List.fromList(bytes));
    return byteData.getInt32(0, Endian.little); // idem
  }
}
