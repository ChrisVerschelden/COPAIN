import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:copain/ioHandlers/local_files.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:provider/provider.dart';

import 'screens/copain_screen.dart';
import 'screens/create_screen.dart';
import 'screens/play_screen.dart';

void main() async {
  runApp(CopainApp());
}

class CopainApp extends StatelessWidget {
  const CopainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CopainAppState(),
      child: MaterialApp(
        title: 'COPAIN App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        home: MainHomeScreen(),
      ),
    );
  }
}


class CopainAppState extends ChangeNotifier {


  Map<String, dynamic> copain = {
    "copain_id": "",
    "battery": 0,
    "version": "0.0.0",
    "isDataSync": false,
    "lastSync": DateTime.now().subtract(Duration(days: 69420)),
    "storageUse": 0,
    "storageMax": 0,
  };

  set copainId(String copainId) {
    copain['copain_id'] = copainId;
  }

  set copainBattery(int battery) {
    copain['battery'] = battery;
  }

  set copainVersion(String version) {
    copain['version'] = version;
  }

  set copainIsDataSync(bool isDataSync) {
    copain['isDataSync'] = isDataSync;
  }

  set copainLastSync(DateTime lastSync) {
    copain['lastSync'] = lastSync;
  }

  set copainStorageUse(int storageUse) {
    copain['storageUse'] = storageUse;
  }

  set copainStorageMax(int storageMax) {
    copain['storageMax'] = storageMax;
  }



  Map<String, dynamic> otherCopains = {
    // 'LcUHlhHolfrEAmbt-Dzn1cTUhMNDC9jDPrQ3tDJ7_Sc' : {
    //   "owner": "Chris",
    //   "version": "1.0.0",
    // },
    // "GuL8f2p72011h4-U2aj56dS9T45V4H3R0p2Cw-PRFKo": {
    //   "owner": "Soline",
    //   "version": "1.0.0",
    // },
  };
  var mostRecentCopainVersion = '1.0.1';

  Future<void> saveContextToStorage() async {
    var data = {
        'copain': {
          "copain_id": copain['copain_id'],
          "battery": copain['battery'],
          "version": copain['version'],
          "isDataSync": copain['isDataSync'],
          "lastSync": copain['lastSync'].toString(),
          "storageUse": copain['storageUse'],
          "storageMax": copain['storageMax'],
        },
        'otherCopains': otherCopains,
    };
    await LocalFilesManagement().writeAppData(jsonEncode(data));
  }

  void loadContextFromStorage() {
    var data = {};
    LocalFilesManagement().readAppData().then((value) {
      data = jsonDecode(value);
      print(data);

      copainId = data['copain']['copain_id'] as String;
      copainBattery = data['copain']['battery'] as int;
      copainVersion = data['copain']['version'] as String;
      copainIsDataSync = data['copain']['isDataSync'] as bool;
      copainLastSync = DateTime.parse(data['copain']['lastSync']);
      copainStorageUse = data['copain']['storageUse'] as int;
      copainStorageMax = data['copain']['storageMax'] as int;
      
      data['otherCopains'].forEach((k,v) {
        otherCopains[k] = {
          "owner": v['owner'],
          "version": v['version'],
        };
      });
    });

    notifyListeners();
  }


  // Le périphérique choisi
  BluetoothDevice? _selectedDevice;

  // La connexion série active
  BluetoothConnection? _connection;

  // Buffer des messages reçus
  final List<String> _messages = [];

  // ---------- Getters ----------
  BluetoothDevice? get selectedDevice => _selectedDevice;
  BluetoothConnection? get connection => _connection;
  List<String> get messages => List.unmodifiable(_messages);
  bool get isConnected => _connection != null && _connection!.isConnected;

  // ---------- Mutations ----------
  Future<void> selectDevice(BluetoothDevice device) async {
    _selectedDevice = device;
    notifyListeners();
  }

  /// Ouvre la connexion série avec le device sélectionné.
  Future<void> connect() async {
    if (_selectedDevice == null) {
      throw StateError('Aucun appareil sélectionné');
    }
    try {
      _connection = await BluetoothConnection.toAddress(_selectedDevice!.address);
      // Écoute les données entrantes
      _connection!.input?.listen(_onDataReceived).onDone(() {
        // Déconnexion côté serveur ou perte de lien
        disconnect();
      });
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void _onDataReceived(Uint8List data) {
    // Convertir le flux brut en texte UTF‑8
    final String incoming = String.fromCharCodes(data);
    _messages.add(incoming);
    notifyListeners();
  }

  /// Envoie une chaîne de caractères vers l’ESP32.
  void send(String text) {
    if (!isConnected) return;
    _connection!.output.add(Uint8List.fromList(text.codeUnits));
    _connection!.output.allSent; // assure que le buffer est vidé
    // Optionnel : ajouter le texte envoyé au log local
    _messages.add('➡️ $text');
    notifyListeners();
  }

  /// Ferme proprement la connexion.
  Future<void> disconnect() async {
    await _connection?.close();
    _connection = null;
    notifyListeners();
  }

  /// Nettoie le journal (utile quand on revient sur l’écran).
  void clearLog() {
    _messages.clear();
    notifyListeners();
  }
}

class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 1;

  final List<Widget> _widgetOptions = const [
    PlayScreen(),
    CopainScreen(),
    CreateScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void loadAppData(appState) {
    // Kick off the async load (does not block UI thread)
    appState.loadContextFromStorage();
  }


  @override
  Widget build(BuildContext context) {
    var appState = context.watch<CopainAppState>();
    WidgetsBinding.instance.addPostFrameCallback((_) => loadAppData(appState));
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.blueGrey,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.videogame_asset),
            label: 'jouer',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.smart_toy),
            label: 'copain',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_fix_high),
            label: 'créer',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}