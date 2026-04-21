import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import '../models/proxy_config.dart';

class ProxyConfigScreen extends StatefulWidget {
  const ProxyConfigScreen({super.key});

  @override
  State<ProxyConfigScreen> createState() => _ProxyConfigScreenState();
}

class _ProxyConfigScreenState extends State<ProxyConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController = TextEditingController(text: "1080");
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  
  ProxyType type = ProxyType.socks5;
  String pingResult = "";
  bool isPinging = false;

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _pasteFromClipboard() async {
    ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null) {
      String text = data.text!.trim();
      _parseConfigString(text);
    }
  }

  void _parseConfigString(String config) {
    try {
      if (config.startsWith('vless://')) {
        setState(() => type = ProxyType.vless);
        // vless://uuid@host:port?params
        final uri = Uri.parse(config);
        _hostController.text = uri.host;
        _portController.text = uri.port.toString();
        _userController.text = uri.userInfo; // UUID
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('VLESS config loaded')));
      } else if (config.startsWith('socks5://') || config.startsWith('socks://')) {
        setState(() => type = ProxyType.socks5);
        final uri = Uri.parse(config.replaceFirst('socks5://', 'socks://'));
        _hostController.text = uri.host;
        _portController.text = uri.port.toString();
        if (uri.userInfo.isNotEmpty) {
          final parts = uri.userInfo.split(':');
          _userController.text = parts[0];
          if (parts.length > 1) _passController.text = parts[1];
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SOCKS5 config loaded')));
      } else if (config.startsWith('http://') || config.startsWith('https://')) {
        setState(() => type = ProxyType.http);
        final uri = Uri.parse(config);
        _hostController.text = uri.host;
        _portController.text = uri.port.toString();
        if (uri.userInfo.isNotEmpty) {
          final parts = uri.userInfo.split(':');
          _userController.text = parts[0];
          if (parts.length > 1) _passController.text = parts[1];
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('HTTP config loaded')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unknown config format')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to parse config')));
    }
  }

  Future<void> _pingServer() async {
    final host = _hostController.text;
    final portStr = _portController.text;
    if (host.isEmpty || portStr.isEmpty) return;

    final port = int.tryParse(portStr);
    if (port == null) return;

    setState(() {
      isPinging = true;
      pingResult = "Pinging...";
    });

    try {
      final stopwatch = Stopwatch()..start();
      final socket = await Socket.connect(host, port, timeout: const Duration(seconds: 5));
      stopwatch.stop();
      socket.destroy();
      setState(() {
        pingResult = "${stopwatch.elapsedMilliseconds} ms";
      });
    } catch (e) {
      setState(() {
        pingResult = "Failed (Timeout/Error)";
      });
    } finally {
      setState(() {
        isPinging = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Proxy Server"),
        actions: [
          IconButton(
            icon: const Icon(Icons.content_paste),
            tooltip: "Paste config (vless://, socks5://)",
            onPressed: _pasteFromClipboard,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  "Tip: You can paste a vless:// or socks5:// link from your clipboard using the icon in the top right.",
                  style: TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<ProxyType>(
                value: type,
                decoration: const InputDecoration(labelText: "Protocol"),
                items: ProxyType.values.map((t) => DropdownMenuItem(
                  value: t,
                  child: Text(t.name.toUpperCase()),
                )).toList(),
                onChanged: (val) => setState(() => type = val!),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _hostController,
                      decoration: const InputDecoration(
                        labelText: "Host / IP",
                        hintText: "example.com",
                      ),
                      validator: (val) => val == null || val.isEmpty ? "Required" : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _portController,
                      decoration: const InputDecoration(labelText: "Port"),
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty ? "Req" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Пинг секция
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: isPinging ? null : _pingServer,
                    icon: const Icon(Icons.network_ping),
                    label: const Text("Ping TCP"),
                  ),
                  const SizedBox(width: 20),
                  if (pingResult.isNotEmpty)
                    Text(
                      pingResult,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: pingResult.contains('ms') ? Colors.green : Colors.red,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 20),
              const Text("Authentication / UUID", style: TextStyle(color: Colors.grey)),
              TextFormField(
                controller: _userController,
                decoration: InputDecoration(
                  labelText: type == ProxyType.vless ? "UUID" : "Username",
                ),
              ),
              if (type != ProxyType.vless)
                TextFormField(
                  controller: _passController,
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // TODO: Save config to SharedPreferences or BLoC
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Configuration saved!')),
                    );
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.check),
                label: const Text("SAVE CONFIGURATION"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
