import 'package:flutter/material.dart';

class AppsSelectionScreen extends StatefulWidget {
  const AppsSelectionScreen({super.key});

  @override
  State<AppsSelectionScreen> createState() => _AppsSelectionScreenState();
}

class _AppsSelectionScreenState extends State<AppsSelectionScreen> {
  bool isIncludeMode = true; // true = Proxy ONLY selected, false = Proxy ALL EXCEPT selected

  final List<AppInfoMock> mockApps = [
    AppInfoMock(name: "Telegram", packageName: "org.telegram.messenger", isSelected: true),
    AppInfoMock(name: "YouTube", packageName: "com.google.android.youtube", isSelected: false),
    AppInfoMock(name: "Instagram", packageName: "com.instagram.android", isSelected: false),
    AppInfoMock(name: "Chrome", packageName: "com.android.chrome", isSelected: false),
    AppInfoMock(name: "Spotify", packageName: "com.spotify.music", isSelected: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Apps"),
      ),
      body: Column(
        children: [
          // Переключатель режима
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text("Include"), icon: Icon(Icons.add_circle_outline)),
                ButtonSegment(value: false, label: Text("Exclude"), icon: Icon(Icons.remove_circle_outline)),
              ],
              selected: {isIncludeMode},
              onSelectionChanged: (Set<bool> newSelection) {
                setState(() {
                  isIncludeMode = newSelection.first;
                });
              },
            ),
          ),
          
          const Divider(),

          Expanded(
            child: ListView.builder(
              itemCount: mockApps.length,
              itemBuilder: (context, index) {
                final app = mockApps[index];
                return CheckboxListTile(
                  secondary: CircleAvatar(child: Text(app.name[0])),
                  title: Text(app.name),
                  subtitle: Text(app.packageName),
                  value: app.isSelected,
                  onChanged: (val) {
                    setState(() {
                      app.isSelected = val ?? false;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context),
        label: const Text("Save Selection"),
        icon: const Icon(Icons.save),
      ),
    );
  }
}

class AppInfoMock {
  final String name;
  final String packageName;
  bool isSelected;

  AppInfoMock({required this.name, required this.packageName, this.isSelected = false});
}
