import 'package:copain/bluetooth/device_selection_screen.dart';
import 'package:copain/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CopainScreen extends StatelessWidget {
  const CopainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    var appState = context.watch<CopainAppState>();
    

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gère tes COPAINs !'),
        centerTitle: true,
      ),
      body : Center(
        child: Column(
          children: [
            CopainCard(copainID: appState.copain["copain_id"].toString(),),
            Text(
              "Les COPAINs de mes copains", 
              style: theme.textTheme.headlineSmall
            ),
            ElevatedButton.icon(
                icon: const Icon(Icons.bluetooth_searching),
                label: const Text('Choisir un appareil Bluetooth'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                onPressed: () {
                  // Navigation vers l’écran de sélection
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DeviceSelectionScreen(),
                    ),
                  );
                }
            ),
            for (var copainID in appState.otherCopains.keys) CopainCard(copainID: copainID,),
          ],
        ),
      ),
    );
  }

  void newMethod(CopainAppState appState) => appState.loadContextFromStorage();
}

class CopainCard extends StatelessWidget {
  const CopainCard({super.key, required this.copainID});

  final String copainID;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    var appState = context.watch<CopainAppState>();
    var myCopain = copainID == appState.copain["copain_id"] ;
    var copainInfos = myCopain ? appState.copain : appState.otherCopains[copainID] as Map<String, dynamic> ;
    
    return Card(
      margin: const EdgeInsets.all(20.0),
      color: theme.colorScheme.primary,
      child: Column(
        children: [
          Text(
            myCopain ? "Mon COPAIN" : "COPAIN de ${copainInfos["owner"]}", 
            style: theme.textTheme.headlineSmall!.copyWith(color: theme.colorScheme.onPrimary)
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 10,
              children: [
                Image(
                  image: AssetImage("assets/robot.png"),
                  width: 100,
                  color: theme.colorScheme.onPrimary
                ),
                myCopain ? CopainInfo(copainInfos: copainInfos): CopainInteract(copainID: appState.copain["copain_id"] as String),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CopainInfo extends StatelessWidget {
  const CopainInfo({super.key, required this.copainInfos});
  
  final Map<String, dynamic> copainInfos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    var battery = copainInfos["battery"] as int;
    var version = copainInfos["version"] as String;
    var isDataSync = copainInfos["isDataSync"] as bool;
    var lastSync = copainInfos["lastSync"] as DateTime;
    var storageUse = copainInfos["storageUse"] as int;
    var storageMax = copainInfos["storageMax"] as int;

    return DefaultTextStyle(
      style: theme.textTheme.headlineSmall!.copyWith(
        color: theme.colorScheme.onPrimary,
        fontSize: 14
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Batterie : $battery%"),
           Text("Version : $version"),
          Text("Données synchro : ${isDataSync ? "Oui" : "Non"}"),
          Text("Dernière synchro : ${DateTime.now().difference(lastSync).inDays.toString()} jours"),
          Text("Stockage utilisé : ${storageUse ~/ 1000}GB / ${storageMax ~/ 1000}GB"),
        ],
      ),
    );
  }
}


class CopainInteract extends StatelessWidget {
  const CopainInteract({super.key, required this.copainID});
  
  final String copainID;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTextStyle(
      style: theme.textTheme.headlineSmall!.copyWith(
        color: theme.colorScheme.onPrimary,
        fontSize: 14
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElevatedButton(onPressed: () {}, child: Text("envoyer".toUpperCase())),
          ElevatedButton(onPressed: () {}, child: Text("gérer".toUpperCase())),
        ],
      ),
    );
  }
}




















