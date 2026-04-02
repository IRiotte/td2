import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:td2/models/task.dart';
import 'package:td2/repository/task_repository.dart';
import 'package:td2/viewmodels/setting_view_model.dart';

class TaskViewModel extends ChangeNotifier {
  List<Task> liste = [];
  final _repository = TaskRepository();
  final _supabase = Supabase.instance.client;

  Future<void> initTasks(String pseudo) async {
    final myPseudo = pseudo.trim();

    final allLocal = await _repository.getAllTasks();
    liste = allLocal.where((task) {
      bool isOwner = task.owner.trim() == myPseudo;

      bool isParticipant = task.sharedWith.any((name) => name.trim() == myPseudo);

      return isOwner || isParticipant;
    }).toList();

    notifyListeners();

    try {
      final response = await _supabase
          .from('tasks')
          .select()
          .or('owner.eq.$myPseudo,shared_with.ilike.%$myPseudo%');

      for (var row in response) {
        Task taskSupa = Task.fromMap(row);

        bool amIParticipant = taskSupa.sharedWith.any((name) => name.trim() == myPseudo);
        bool amIOwner = taskSupa.owner.trim() == myPseudo;

        if (amIOwner || amIParticipant) {
          if (!liste.any((t) => t.id == taskSupa.id)) {
            liste.add(taskSupa);
            await _repository.insertTask(taskSupa);
          }
        }
      }
      notifyListeners();
    } catch (e) {
      print("Erreur synchro partagée : $e");
    }
  }

  Future<void> loadFromLocal(String pseudo) async {
    final myPseudo = pseudo.trim();
    final allLocal = await _repository.getAllTasks();

    liste = allLocal.where((t) =>
    t.owner.trim() == myPseudo ||
        t.sharedWith.any((name) => name.trim() == myPseudo)
    ).toList();

    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await _repository.insertTask(task);
    liste.add(task);

    if (task.isExported) {
      try {
        await _supabase.from('tasks').insert(task.toMap());
      } catch (e) {
        print("Erreur export Supabase: $e");
      }
    }
    notifyListeners();
  }

  Future<void> updateTask(Task updatedTask) async {
    await _repository.updateTask(updatedTask);
    int index = liste.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      liste[index] = updatedTask;
    }

    if (updatedTask.isExported) {
      try {
        await _supabase.from('tasks').update(updatedTask.toMap()).eq('id', updatedTask.id);
      } catch (e) {
        print("Erreur update Supabase: $e");
      }
    }
    notifyListeners();
  }

  Future<void> deleteTask(Task task) async {
    await _repository.deleteTask(task.id);
    liste.remove(task);

    if (task.isExported) {
      try {
        await _supabase.from('tasks').delete().eq('id', task.id);
      } catch (e) {
        print("Erreur delete Supabase: $e");
      }
    }
    notifyListeners();
  }
}