import 'package:flutter/material.dart';
import '../services/participation_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Rewards"), centerTitle: true),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ParticipationService.getHistory(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No trips completed yet."));
          }
          final logs = snapshot.data!.reversed.toList();
          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final item = logs[index];
              return Card(
                elevation: 0,
                color: const Color(0xFFF8F9FA),
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: const CircleAvatar(backgroundColor: Color(0xFF33CCFF), child: Icon(Icons.check, color: Colors.white)),
                  title: Text(item['name'] ?? "Fair", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${item['address']}\n${item['time']}"),
                  trailing: Text("+${item['points']}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}