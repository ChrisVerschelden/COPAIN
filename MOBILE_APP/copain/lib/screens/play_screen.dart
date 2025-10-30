import 'package:flutter/material.dart';
import 'package:flutter_joystick/flutter_joystick.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Joystick(
        listener: (details) {
          print(details.x.toString() + " : " + details.y.toString());
        },
      
      ),
    );
  }
}