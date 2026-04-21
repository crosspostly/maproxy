import 'package:flutter/material.dart';
import 'apps_selection_screen.dart';
import 'proxy_config_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isConnected = false;

  void toggleConnection() {
    setState(() {
      isConnected = !isConnected;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MAProxy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProxyConfigScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Статус подключения
            _ConnectionStatus(isConnected: isConnected),
            const SizedBox(height: 50),
            
            // Кнопка Power
            GestureDetector(
              onTap: toggleConnection,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isConnected ? Colors.blue.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
                  border: Border.all(
                    color: isConnected ? Colors.blue : Colors.grey,
                    width: 4,
                  ),
                ),
                child: Icon(
                  Icons.power_settings_new,
                  size: 80,
                  color: isConnected ? Colors.blue : Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 50),

            // Быстрые настройки (Пресеты)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Quick Presets", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _PresetButton(label: "Telegram", icon: Icons.send, isActive: true),
                      _PresetButton(label: "YouTube", icon: Icons.play_circle_fill, isActive: false),
                      _PresetButton(label: "Instagram", icon: Icons.camera_alt, isActive: false),
                    ],
                  ),
                ],
              ),
            ),
            
            const Spacer(),
            
            // Кнопка выбора приложений
            ListTile(
              leading: const Icon(Icons.apps),
              title: const Text("Select Proxy Apps"),
              subtitle: const Text("Choose which apps go through proxy"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AppsSelectionScreen()),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ConnectionStatus extends StatelessWidget {
  final bool isConnected;
  const _ConnectionStatus({required this.isConnected});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          isConnected ? "CONNECTED" : "DISCONNECTED",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isConnected ? Colors.green : Colors.red,
          ),
        ),
        const Text("IP: 1.2.3.4 (Germany)", style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}

class _PresetButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;

  const _PresetButton({required this.label, required this.icon, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: isActive ? Colors.blue : Colors.grey.withOpacity(0.2),
          child: Icon(icon, color: isActive ? Colors.white : Colors.grey),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
