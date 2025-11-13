import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:http/http.dart' as http;
import 'package:encrypt/encrypt.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'P2P Messenger',
      theme: ThemeData(
        primaryColor: Colors.green,
        accentColor: Colors.greenAccent,
      ),
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class Contact {
  String username;
  String lastMessage;
  String ip;
  String code;
  Contact({required this.username, this.lastMessage = '', this.ip = '', this.code = ''});
}

class Message {
  String text;
  bool isSent;
  DateTime time;
  Message({required this.text, required this.isSent, required this.time});
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Contact> contacts = [];
  Map<String, List<Message>> messages = {};
  String serverUrl = "https://p2pserver-gfhg.onrender.com";
  TextEditingController friendController = TextEditingController();

  // -----------------------------
  // Encryption helper
  // -----------------------------
  String encryptMessage(String msg, String code) {
    final key = Key.fromUtf8(code.padRight(32, '0').substring(0, 32));
    final iv = IV.fromLength(16);
    final encrypter = Encrypter(AES(key));
    return encrypter.encrypt(msg, iv: iv).base64;
  }

  String decryptMessage(String encMsg, String code) {
    try {
      final key = Key.fromUtf8(code.padRight(32, '0').substring(0, 32));
      final iv = IV.fromLength(16);
      final encrypter = Encrypter(AES(key));
      return encrypter.decrypt64(encMsg, iv: iv);
    } catch (e) {
      return "DECRYPT_FAIL";
    }
  }

  // -----------------------------
  // Friend request
  // -----------------------------
  Future<void> sendFriendRequest(String friend) async {
    final response = await http.post(
      Uri.parse("$serverUrl/friend-request"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"sender": "Alice", "receiver": friend}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        contacts.add(Contact(username: friend, code: data['code']));
        messages[friend] = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Friend request sent! Code: ${data['code']}")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to send request")));
    }
  }

  // -----------------------------
  // WiFi messaging
  // -----------------------------
  Future<void> sendWifiMessage(Contact contact, String text) async {
    if (contact.ip.isEmpty) return;
    try {
      String enc = encryptMessage(text, contact.code);
      Socket socket = await Socket.connect(contact.ip, 5555, timeout: Duration(seconds: 5));
      socket.write(enc);
      socket.destroy();
      setState(() {
        messages[contact.username]?.add(Message(text: text, isSent: true, time: DateTime.now()));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to send message over WiFi")));
    }
  }

  // -----------------------------
  // Bluetooth P2P messaging (simplified)
  // -----------------------------
  FlutterBluePlus flutterBlue = FlutterBluePlus.instance;
  List<BluetoothDevice> btDevices = [];

  void startScan() {
    flutterBlue.startScan(timeout: Duration(seconds: 4));
    flutterBlue.scanResults.listen((results) {
      for (ScanResult r in results) {
        if (!btDevices.contains(r.device)) {
          setState(() {
            btDevices.add(r.device);
          });
        }
      }
    });
  }

  // -----------------------------
  // UI Helpers
  // -----------------------------
  void showAddFriendDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Friend"),
        content: TextField(
          controller: friendController,
          decoration: InputDecoration(hintText: "Friend username"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text("Cancel")
          ),
          TextButton(
            onPressed: () {
              sendFriendRequest(friendController.text);
              friendController.clear();
              Navigator.pop(context);
            },
            child: Text("Send")
          ),
        ],
      )
    );
  }

  Widget buildChatTile(Contact c) {
    return ListTile(
      title: Text(c.username, style: TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(messages[c.username]?.isNotEmpty == true ? messages[c.username]!.last.text : ""),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(contact: c, messages: messages[c.username]!, sendMessage: sendWifiMessage)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("P2P Messenger"),
      ),
      body: ListView.builder(
        itemCount: contacts.length,
        itemBuilder: (_, i) => buildChatTile(contacts[i]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddFriendDialog,
        child: Icon(Icons.person_add),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Contact contact;
  final List<Message> messages;
  final Function(Contact, String) sendMessage;
  ChatScreen({required this.contact, required this.messages, required this.sendMessage});
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  TextEditingController msgController = TextEditingController();

  void send() {
    String text = msgController.text.trim();
    if (text.isEmpty) return;
    widget.sendMessage(widget.contact, text);
    msgController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.contact.username)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.messages.length,
              itemBuilder: (_, i) {
                Message m = widget.messages[i];
                return Align(
                  alignment: m.isSent ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: m.isSent ? Colors.green[200] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(m.text),
                  ),
                );
              }
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: msgController,
                  decoration: InputDecoration(hintText: "Type a message"),
                ),
              ),
              IconButton(
                icon: Icon(Icons.send),
                onPressed: send,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
