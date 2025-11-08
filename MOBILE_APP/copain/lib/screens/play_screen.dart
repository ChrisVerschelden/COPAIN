import 'package:copain/ioHandlers/local_files.dart';
import 'package:copain/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_joystick/flutter_joystick.dart';
import 'package:copain/ioHandlers/api.dart';
import 'package:provider/provider.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) {

    var appState = context.watch<CopainAppState>();

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(onPressed: () {callServer();}, child: Text("Hello")),
        ElevatedButton(onPressed: () {listFiles();}, child: Text("lister les fichiers")),
        ElevatedButton(onPressed: () {appState.saveContextToStorage();}, child: Text("sauvegarder context actuel")),
        ElevatedButton(onPressed: () {appState.loadContextFromStorage();}, child: Text("charger context sauvegardé")),
        Center(
          child: Joystick(
            listener: (details) {
              print("${details.x} : ${details.y}");
            },
          ),
        ),
      ],
    );
  }

  void callServer() async {
    // try {
    //   print('Connecting to server');
    //   var socket = await Socket.connect('212.104.214.101', 63035); // Connect to server
    //   print('Connected to server');

    //   // Send data to the server
    //   socket.write('LIST_FILES');

      
    //   // Listen for responses from the server
    //   socket.listen(
    //     (data) {
    //       print(String.fromCharCodes(data).trim());
    //     },
    //     onDone: () {
    //       print('Connection closed by server');
    //       socket.destroy();
    //     },
    //     onError: (error) {
    //       print('Error: $error');
    //     },
    //   );

    //   // Close the connection after sending a message
    //   await Future.delayed(Duration(seconds: 2));
    //   socket.close();
    // } catch (e) {
    //   print('Unable to connect: $e');
    // }
    print('calling api');
    const ip = '146.70.226.196';
    const port = '64411';
    const baseUrl = 'http://$ip:$port';
    const token = 'qg_vgJGn5zLaG_PbTvxWdnwACw3aEoc4dZT2EcXt5so';
    final api = Api(baseUrl: baseUrl, token: token);

    await api.getPublicMessage();
    await api.getProtectedData();
  }
  
  void listFiles() {
    LocalFilesManagement().listOfFiles('/').then( 
      (val) {
        print(val.toString());
      } 
    );
  }

}