import 'package:flutter/material.dart';
import 'package:td2/models/task.dart';

class DetailScreen extends StatelessWidget {
  final Task task;

  const DetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Difficulté : ${task.difficulty}", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text("Durée : ${task.nbhours} heures", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text("Tags : ${task.tags.join(', ')}", style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic)),
            const SizedBox(height: 20),
            const Text("Description :", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(task.description, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}