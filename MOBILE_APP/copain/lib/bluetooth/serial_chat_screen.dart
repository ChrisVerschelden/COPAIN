import 'package:copain/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SerialChatScreen extends StatefulWidget {
  const SerialChatScreen({Key? key}) : super(key: key);

  @override
  State<SerialChatScreen> createState() => _SerialChatScreenState();
}

class _SerialChatScreenState extends State<SerialChatScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _connecting = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initConnection();
  }

  Future<void> _initConnection() async {
    final appState = Provider.of<CopainAppState>(context, listen: false);
    try {
      await appState.connect();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _connecting = false);
    }
  }

  @override
  void dispose() {
    // Fermer la connexion lorsqu’on quitte l’écran
    Provider.of<CopainAppState>(context, listen: false).disconnect();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<CopainAppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(appState.selectedDevice?.name ?? 'Connexion...'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Effacer le journal',
            onPressed: appState.clearLog,
          )
        ],
      ),
      body: _connecting
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Erreur : $_error'))
              : Column(
                  children: [
                    // Zone d’affichage du log
                    Expanded(
                      child: ListView.builder(
                        reverse: true, // le plus récent en bas
                        itemCount: appState.messages.length,
                        itemBuilder: (context, index) {
                          final msg = appState.messages[
                              appState.messages.length - 1 - index];
                          final isSent = msg.startsWith('➡️ ');
                          return Align(
                            alignment:
                                isSent ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  vertical: 2.0, horizontal: 8.0),
                              padding: const EdgeInsets.all(8.0),
                              decoration: BoxDecoration(
                                color: isSent
                                    ? Colors.blueAccent.shade100
                                    : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              child: Text(
                                isSent ? msg.substring(3) : msg,
                                style: TextStyle(
                                    color: isSent ? Colors.white : Colors.black87),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(height: 1),
                    // Champ d’envoi
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              decoration: const InputDecoration(
                                hintText: 'Message à envoyer',
                                border: InputBorder.none,
                              ),
                              onSubmitted: (_) => _send(),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: _send,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Provider.of<CopainAppState>(context, listen: false).send(text);
    _controller.clear();
  }
}