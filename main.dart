// lib/main.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // If running locally, add intl to pubspec. For DartPad it's built-in.

void main() {
  runApp(const VoxumApp());
}

class VoxumApp extends StatelessWidget {
  const VoxumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voxum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF075E54), // WhatsApp-ish green (distinct)
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF075E54)),
        scaffoldBackgroundColor: const Color(0xFFF2F3F5),
      ),
      home: const ChatsHome(),
    );
  }
}

/* --------------------------
   CHATS HOME (list of chats)
   -------------------------- */
class ChatsHome extends StatefulWidget {
  const ChatsHome({super.key});

  @override
  State<ChatsHome> createState() => _ChatsHomeState();
}

class _ChatsHomeState extends State<ChatsHome> {
  String _searchQuery = '';
  bool _showArchived = false;

  // demo chats
  final List<ChatSummary> _chats = [
    ChatSummary(name: 'Asha', last: 'See you soon', time: DateTime.now().subtract(const Duration(minutes: 5)), unread: 2),
    ChatSummary(name: 'Dev Team', last: 'Push to prod?', time: DateTime.now().subtract(const Duration(hours: 2)), unread: 0),
    ChatSummary(name: 'Rohit', last: 'On my way', time: DateTime.now().subtract(const Duration(days: 1)), unread: 1),
    ChatSummary(name: 'Study Group', last: 'Notes uploaded', time: DateTime.now().subtract(const Duration(days: 3)), unread: 0),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _chats.where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: CircleAvatar(child: Icon(Icons.person, color: Colors.white), backgroundColor: Colors.black26),
        ),
        title: const Text('Voxum'),
        actions: [
          IconButton(
            onPressed: () => _openSettings(context),
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
          ),
        ],
        elevation: 1,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0,1))],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  const Icon(Icons.search, color: Colors.black54),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search or start new chat',
                        border: InputBorder.none,
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _searchQuery = ''),
                    icon: const Icon(Icons.clear, color: Colors.black45),
                  ),
                ],
              ),
            ),
          ),

          // Chats list
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final chat = filtered[i];
                return ListTile(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ChatScreen(chatName: chat.name))),
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: _avatarColor(chat.name),
                    child: Text(chat.name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(chat.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(chat.last, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(_timeAgo(chat.time), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      const SizedBox(height: 6),
                      if (chat.unread > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 8),
                          decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(12)),
                          child: Text('${chat.unread}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        )
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.chat),
        onPressed: () {
          // New chat flow (simple demo)
          _openNewChatDialog(context);
        },
      ),
    );
  }

  void _openNewChatDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('New Chat'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Contact name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                setState(() {
                  _chats.insert(0, ChatSummary(name: ctrl.text.trim(), last: 'Say hi!', time: DateTime.now(), unread: 0));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Color _avatarColor(String name) {
    final colors = [Colors.teal, Colors.indigo, Colors.orange, Colors.pink, Colors.green, Colors.brown];
    return colors[name.codeUnitAt(0) % colors.length];
  }

  String _timeAgo(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);
    if (difference.inMinutes < 60) return '${difference.inMinutes}m';
    if (difference.inHours < 24) return '${difference.inHours}h';
    return DateFormat('dd/MM').format(dt);
  }

  void _openSettings(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }
}

/* --------------------------
   CHAT SCREEN
   -------------------------- */

class ChatScreen extends StatefulWidget {
  final String chatName;
  const ChatScreen({required this.chatName, super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final List<Message> _messages = [];
  bool _connected = false;
  String _mode = 'Auto'; // local temporary mode; real mode comes from settings

  // Simulated peer responses for demo (web-friendly)
  Timer? _replyTimer;

  @override
  void dispose() {
    _controller.dispose();
    _replyTimer?.cancel();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(Message(text: text, isMe: true, time: DateTime.now()));
      _controller.clear();
    });
    // Simulate short "network" delay and auto-reply when "connected"
    if (_connected && (_mode == 'WiFi' || _mode == 'Auto')) {
      _replyTimer = Timer(const Duration(milliseconds: 800), () {
        setState(() {
          _messages.add(Message(text: 'Received: $text', isMe: false, time: DateTime.now()));
        });
      });
    } else if (_connected && _mode == 'Bluetooth') {
      // Simulate Bluetooth peer reply
      _replyTimer = Timer(const Duration(milliseconds: 1200), () {
        setState(() {
          _messages.add(Message(text: 'Peer (BT): got it — $text', isMe: false, time: DateTime.now()));
        });
      });
    } else {
      // not connected -> show toast-like snackbar
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not connected. Toggle connection in the AppBar.')));
    }
  }

  void _toggleConnection() {
    setState(() {
      _connected = !_connected;
    });
  }

  void _openModeSelector() async {
    final result = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const ModeSelectorScreen()));
    if (result != null) {
      setState(() => _mode = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Theme.of(context).primaryColor,
        title: Row(
          children: [
            const SizedBox(width: 8),
            CircleAvatar(backgroundColor: Colors.black26, child: Text(widget.chatName[0], style: const TextStyle(color: Colors.white))),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.chatName, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(_connected ? 'Online • $_mode' : 'Offline • $_mode', style: const TextStyle(fontSize: 12))
            ])
          ],
        ),
        actions: [
          IconButton(onPressed: _toggleConnection, icon: Icon(_connected ? Icons.wifi : Icons.wifi_off)),
          IconButton(onPressed: _openModeSelector, icon: const Icon(Icons.swap_horiz)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final msg = _messages[_messages.length - 1 - idx];
                return Align(
                  alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: msg.isMe ? Theme.of(context).primaryColor : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(12),
                            topRight: const Radius.circular(12),
                            bottomLeft: Radius.circular(msg.isMe ? 12 : 0),
                            bottomRight: Radius.circular(msg.isMe ? 0 : 12),
                          ),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0,1))],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(msg.text, style: TextStyle(color: msg.isMe ? Colors.white : Colors.black87)),
                              const SizedBox(height: 6),
                              Text(DateFormat('HH:mm').format(msg.time), style: TextStyle(color: msg.isMe ? Colors.white70 : Colors.black45, fontSize: 10)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // input bar
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              color: Colors.transparent,
              child: Row(
                children: [
                  IconButton(onPressed: () {}, icon: const Icon(Icons.emoji_emotions_outlined)),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        fillColor: Colors.white,
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FloatingActionButton.small(
                    backgroundColor: Theme.of(context).primaryColor,
                    onPressed: _send,
                    child: const Icon(Icons.send, size: 20),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* --------------------------
   SETTINGS SCREEN
   -------------------------- */

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _mode = 'Auto';
  bool _allowData = true;
  String _serverUrl = 'https://example.com'; // placeholder

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), backgroundColor: Theme.of(context).primaryColor),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Communication Mode'),
            subtitle: Text(_mode),
            trailing: TextButton(onPressed: _pickMode, child: const Text('Change')),
          ),
          SwitchListTile(
            value: _allowData,
            onChanged: (v) => setState(() => _allowData = v),
            title: const Text('Allow Mobile Data & WiFi messaging'),
            subtitle: const Text('When off, Voxum uses Bluetooth/local only'),
          ),
          ListTile(
            title: const Text('Server URL'),
            subtitle: Text(_serverUrl),
            onTap: _editServer,
          ),
          const Divider(),
          ListTile(
            title: const Text('Bluetooth Demo (discover peers)'),
            trailing: ElevatedButton(onPressed: _openBTDemo, child: const Text('Open')),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Notes: This demo UI is web-friendly. To enable real Bluetooth and server messaging, see comments in code.',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickMode() async {
    final r = await showDialog<String>(
      context: context,
      builder: (_) {
        String sel = _mode;
        return AlertDialog(
          title: const Text('Choose mode'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile(value: 'Auto', groupValue: sel, title: const Text('Auto'), onChanged: (v) => sel = v!),
              RadioListTile(value: 'Bluetooth', groupValue: sel, title: const Text('Bluetooth'), onChanged: (v) => sel = v!),
              RadioListTile(value: 'WiFi', groupValue: sel, title: const Text('WiFi/Data'), onChanged: (v) => sel = v!),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(context, sel), child: const Text('Set')),
          ],
        );
      },
    );
    if (r != null) setState(() => _mode = r);
  }

  Future<void> _editServer() async {
    final ctrl = TextEditingController(text: _serverUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Server URL'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'https://...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) setState(() => _serverUrl = result);
  }

  void _openBTDemo() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BluetoothDemoScreen()));
  }
}

/* --------------------------
   MODE SELECTOR (small)
   -------------------------- */

class ModeSelectorScreen extends StatelessWidget {
  const ModeSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Mode'), backgroundColor: Theme.of(context).primaryColor),
      body: Column(
        children: [
          ListTile(title: const Text('Auto'), subtitle: const Text('Try Bluetooth first, fallback to server'), onTap: () => Navigator.pop(context, 'Auto')),
          ListTile(title: const Text('Bluetooth'), subtitle: const Text('Offline P2P'), onTap: () => Navigator.pop(context, 'Bluetooth')),
          ListTile(title: const Text('WiFi'), subtitle: const Text('Server/online messaging'), onTap: () => Navigator.pop(context, 'WiFi')),
        ],
      ),
    );
  }
}

/* --------------------------
   BLUETOOTH DEMO (SIMULATED)
   -------------------------- */

class BluetoothDemoScreen extends StatefulWidget {
  const BluetoothDemoScreen({super.key});

  @override
  State<BluetoothDemoScreen> createState() => _BluetoothDemoScreenState();
}

class _BluetoothDemoScreenState extends State<BluetoothDemoScreen> {
  final List<String> _peers = [];
  bool _scanning = false;

  void _startScan() {
    setState(() {
      _peers.clear();
      _scanning = true;
    });
    // Simulate scanning results
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _peers.addAll(['Voxum-Asha', 'Voxum-Dev', 'Car-Headunit']);
      });
    });
    Future.delayed(const Duration(seconds: 4), () => setState(() => _scanning = false));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bluetooth Demo'), backgroundColor: Theme.of(context).primaryColor),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: _scanning ? null : _startScan,
              icon: const Icon(Icons.bluetooth_searching),
              label: Text(_scanning ? 'Scanning...' : 'Scan for peers'),
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor),
            ),
          ),
          Expanded(
            child: _peers.isEmpty
                ? const Center(child: Text('No peers found yet — try scanning.'))
                : ListView.separated(
                    itemCount: _peers.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) => ListTile(
                      leading: const Icon(Icons.bluetooth),
                      title: Text(_peers[i]),
                      trailing: ElevatedButton(
                        onPressed: () {
                          // TODO: Connect via Bluetooth package
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pretend connect to ${_peers[i]}')));
                        },
                        child: const Text('Connect'),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/* --------------------------
   SIMPLE MODELS
   -------------------------- */
class ChatSummary {
  final String name;
  final String last;
  final DateTime time;
  final int unread;
  ChatSummary({required this.name, required this.last, required this.time, required this.unread});
}

class Message {
  final String text;
  final bool isMe;
  final DateTime time;
  Message({required this.text, required this.isMe, required this.time});
}

/* --------------------------
   NOTES: Where to plug real networking
   --------------------------

  1) Bluetooth:
     - Replace the simulated peer scanner in BluetoothDemoScreen with real scanning and connection.
     - Recommended packages:
       - flutter_blue_plus (BLE)  -> for modern BLE usage
       - flutter_bluetooth_serial -> for classic Bluetooth sockets (RFCOMM)
     - Example flow (high-level):
       * Scan for devices
       * Connect to device socket
       * Use a Stream to read bytes and write to socket for messages
       * Add Android permissions: BLUETOOTH, BLUETOOTH_ADMIN, ACCESS_COARSE/FINE_LOCATION (depending on Android version)
       * On Android 12+, request nearby devices / BLUETOOTH_CONNECT / BLUETOOTH_SCAN

  2) WiFi / Server:
     - Use `http` or `web_socket_channel` package to talk to your server (Flask / Node / Dart).
     - Example: send messages via POST / GET; use WebSocket for live chat.
     - For production, use authentication and TLS (https).
     - Server sample: a simple Flask app with WebSocket (flask-socketio) works well as relay.

  3) State & Architecture:
     - When integrating real networking, move connection state into a provider/riverpod/bloc.
     - Keep UI (this code) separate and call methods to connect/send.

  4) Android manifest additions:
     - Add INTERNET permission
     - For Bluetooth add platform-specific perms and runtime requests

  This demo app is intentionally self-contained so you can test the full UI on web/iPad.
*/

