import 'package:copain/bluetooth/serial_chat_screen.dart';
import 'package:copain/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:provider/provider.dart';

class DeviceSelectionScreen extends StatefulWidget {
  const DeviceSelectionScreen({super.key});

  @override
  State<DeviceSelectionScreen> createState() => _DeviceSelectionScreenState();
}

class _DeviceSelectionScreenState extends State<DeviceSelectionScreen> {
  List<BluetoothDevice> _devices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _discoverDevices();
  }

  Future<void> _discoverDevices() async {
    setState(() => _loading = true);
    try {
      // Demande la liste des appareils jumelés + découverts
      final bonded = await FlutterBluetoothSerial.instance.getBondedDevices();
      // Vous pouvez lancer un scan si vous voulez les non‑jumelés :
      // final discovered = await FlutterBluetoothSerial.instance.startDiscovery().toList();
      setState(() => _devices = bonded);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<CopainAppState>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sélectionner un appareil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _discoverDevices,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              itemCount: _devices.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final device = _devices[index];
                return ListTile(
                  leading: const Icon(Icons.bluetooth),
                  title: Text(device.name ?? 'Inconnu'),
                  subtitle: Text(device.address),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    await appState.selectDevice(device);
                    // Après sélection, on passe directement à l’écran de chat
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const SerialChatScreen()),
                    );
                  },
                );
              },
            ),
    );
  }
}