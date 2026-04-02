import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:td2/UI/detailscreen.dart';
import 'package:td2/UI/add_task.dart';
import 'package:td2/viewmodels/task_view_model.dart';
import 'package:td2/viewmodels/setting_view_model.dart';
import 'package:td2/UI/detailscreen.dart';


class ScreenOne extends StatelessWidget {
  const ScreenOne({super.key});

  @override
  Widget build(BuildContext context) {
    final taskVM = context.watch<TaskViewModel>();
    final myTasks = context.watch<TaskViewModel>().liste;

    return ListView.builder(
      itemCount: taskVM.liste.length,
      itemBuilder: (context, index) {
        final task = taskVM.liste[index];
        final myPseudo = context.read<SettingViewModel>().currentPseudo.trim();

        final isSharedWithMe = task.owner.trim().toLowerCase() != myPseudo.toLowerCase();

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          color: isSharedWithMe ? Colors.blue.shade50 : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: isSharedWithMe
                ? BorderSide(color: Colors.blue.shade200, width: 1)
                : BorderSide.none,
          ),
          child: ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => DetailScreen(task: task)),
              );
            },
            leading: CircleAvatar(
              backgroundColor: isSharedWithMe ? Colors.blue : Colors.grey.shade300,
              child: Icon(
                isSharedWithMe ? Icons.people : Icons.person,
                color: Colors.white,
              ),
            ),
            title: Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.description),
                if (isSharedWithMe)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      "Propriétaire : ${task.owner}",
                      style: TextStyle(color: Colors.blue.shade700, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            trailing: isSharedWithMe
                ? const Icon(Icons.lock_outline, size: 20)
                : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.orange),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddTask(taskToEdit: task)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => taskVM.deleteTask(task),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}