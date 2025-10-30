import 'package:english_words/english_words.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/copain_screen.dart';
import 'screens/create_screen.dart';
import 'screens/play_screen.dart';

import 'dart:io';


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
  var current = WordPair.random();

  void getNext(){
    current = WordPair.random();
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

  @override
  Widget build(BuildContext context) {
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





  //   var appState = context.watch<CopainAppState>();
  //   var pair = appState.current;

  //   return Scaffold(
  //     body: Center(
  //       child: Column(
  //         spacing: 20,
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Text('A random idea:'),
  //           BigCard(pair: pair),
  //           ElevatedButton(
  //             onPressed: () {
  //               appState.getNext();
  //             },
  //             child: Text('Next'),
  //           ),
        
  //         ],
  //       ),
  //     ),
  //   );
  // }
//}

// class BigCard extends StatelessWidget {
//   const BigCard({
//     super.key,
//     required this.pair,
//   });

//   final WordPair pair;

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     final style = theme.textTheme.displayMedium!.copyWith(
//       color: theme.colorScheme.onPrimary,
//     );

//     return Card(
//       color: theme.colorScheme.primary,
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Text(
//           pair.asCamelCase, 
//           style: style,
//           semanticsLabel: "${pair.first} ${pair.second}",
//         ),
//       ),
//     );
//   }
// }




// try {
              //   print('Connecting to server');
              //   var socket = await Socket.connect('159.26.112.14', 47184); // Connect to server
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