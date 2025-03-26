import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pfc_app/core/settings/constants/ble_constants.dart';
import 'package:pfc_app/features/ble/presentation/viewmodel/scan_page_model_view.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  ScanPageModelView viewModel = GetIt.I<ScanPageModelView>();

  @override
  void initState() {
    viewModel.bleHandler.requestPermissions();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Escaneando dispositivos")),
      body: Column(
        children: <Widget>[
          const SizedBox(height: 15),
          const Text("Devices:", style: TextStyle(fontSize: 40)),
          Expanded(
            child: ListenableBuilder(
              listenable: viewModel.bleHandler,
              builder: (context, child) {
                if (viewModel.bleHandler.discoveredDevices.isEmpty) {
                  return const Center(
                    child: Text(
                      "Nenhum dispositivo encontrado",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: viewModel.bleHandler.discoveredDevices.length,
                  itemBuilder: (context, index) {
                    var device = viewModel.bleHandler.discoveredDevices[index];

                    return ListTile(
                      title: Text(
                        device.name.isNotEmpty ? device.name : "Unknown Device",
                      ),
                      subtitle: Text(device.id),
                      trailing:
                          viewModel.deviceConnected == device.id
                              ? const Text(
                                bleConnected,
                                style: TextStyle(color: Colors.red),
                              )
                              : null,
                      onTap: () {
                        viewModel.connectToDevice(device.id);
                      },
                    );
                  },
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  physics: const ScrollPhysics(),
                );
              },
            ),
          ),
          Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child:
                    viewModel.scanning
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                          onPressed: () async {
                            int status =
                                await viewModel.bleHandler
                                    .checkBluetoothStatus();
                            if (status == 0) {
                              setState(() {
                                viewModel.scanning = true;
                              });
                              await viewModel.bleHandler.startScan();
                              setState(() {
                                viewModel.scanning = false;
                              });
                            } else {
                              String msg = viewModel.bleHandler.getStatusMsg(
                                status,
                              );
                              viewModel.error(msg);
                            }
                          },
                          child: const Text("Scan"),
                        ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text("Escanear dispositivos sem nome "),
                    Switch(
                      value:
                          viewModel
                              .bleHandler
                              .enableUnknownDevices, // Aqui você pode alterar o valor
                      onChanged: (value) {
                        setState(() {
                          viewModel.bleHandler.enableUnknownDevices = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
