import 'package:flutter/material.dart';

class CopainScreen extends StatelessWidget {
  const CopainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gère tes COPAINs !'),
        centerTitle: true,
      ),
      body : Center(
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(20.0),
              color: theme.colorScheme.primary,
              child: Column(
                children: [
                  Text(
                    "Mon COPAIN", 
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
                        DefaultTextStyle(
                          style: theme.textTheme.headlineSmall!.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontSize: 14
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Batterie : 69%"),
                              Text(
                                "Version : 1.0.0"),
                              Text(
                                "Données synchro : NON"),
                              Text(
                                "Dernière synchro : 24/12/2025 12:00"),
                              Text(
                                "Stockage utilisé : 5GB / 32GB"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              "Les COPAINs de mes copains", 
              style: theme.textTheme.headlineSmall
            ),

            Card(
              margin: const EdgeInsets.all(20.0),
              color: theme.colorScheme.primary,
              child: Column(
                children: [
                  Text(
                    "COPAIN de Chris", 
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
                        DefaultTextStyle(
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
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Card(
              margin: const EdgeInsets.all(20.0),
              color: theme.colorScheme.primary,
              child: Column(
                children: [
                  Text(
                    "COPAIN de Soline", 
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
                        DefaultTextStyle(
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
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}