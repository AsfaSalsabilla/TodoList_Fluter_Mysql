import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'home.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool isDarkMode = false;
  int totalTasks = 0;
  int completedTasks = 0;

  @override
  void initState() {
    super.initState();
    _fetchTaskStats();
  }

  Future<void> _fetchTaskStats() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/your_api_folder/get_stats.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          totalTasks = data['totalTasks'];
          completedTasks = data['completedTasks'];
        });
      }
    } catch (e) {
      print('Error fetching stats: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    double completionPercentage =
        totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: tdBlue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tema',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SwitchListTile(
              title: const Text('Mode Gelap'),
              value: isDarkMode,
              onChanged: (value) {
                setState(() {
                  isDarkMode = value;
                  // Theme logic bisa ditambahkan nanti
                });
              },
              activeColor: tdBlue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Statistik Tugas',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ListTile(
              title: const Text('Tugas Selesai'),
              trailing: Text('$completedTasks'),
            ),
            ListTile(
              title: const Text('Total Tugas'),
              trailing: Text('$totalTasks'),
            ),
            LinearProgressIndicator(
              value: completionPercentage / 100,
              backgroundColor: tdGrey,
              color: tdBlue,
            ),
            const SizedBox(height: 5),
            Text(
              '${completionPercentage.toStringAsFixed(1)}% Selesai',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: tdRed),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}
