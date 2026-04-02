import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:provider/provider.dart';
import 'package:td2/models/task.dart';
import 'package:td2/viewmodels/task_view_model.dart';
import 'package:td2/viewmodels/setting_view_model.dart';


class AddTask extends StatefulWidget {
  final Task? taskToEdit;
  const AddTask({super.key, this.taskToEdit});

  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.taskToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier la tâche' : 'Ajouter une tâche'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: FormBuilder(
            key: _formKey,
            child: Column(
              children: [
                FormBuilderTextField(
                  name: 'title',
                  initialValue: widget.taskToEdit?.title,
                  decoration: const InputDecoration(labelText: 'Titre de la tâche'),
                ),
                const SizedBox(height: 15),
                FormBuilderTextField(
                  name: 'description',
                  initialValue: widget.taskToEdit?.description,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 15),

                FormBuilderDropdown<int>(
                  name: 'nbhours',
                  initialValue: (widget.taskToEdit?.nbhours ?? 1).clamp(1, 24),
                  decoration: const InputDecoration(labelText: 'Durée estimée'),
                  items: List.generate(24, (index) => index + 1)
                      .map((val) => DropdownMenuItem(
                    value: val,
                    child: Text('$val heure(s)'),
                  ))
                      .toList(),
                ),
                const SizedBox(height: 15),

                FormBuilderSlider(
                  name: 'difficulty',
                  initialValue: (widget.taskToEdit?.difficulty.toDouble() ?? 1.0).clamp(1.0, 10.0),
                  min: 1.0,
                  max: 10.0,
                  divisions: 9,
                  activeColor: Colors.blue,
                  decoration: const InputDecoration(labelText: 'Difficulté (1 = Facile, 10 = Difficile)'),
                ),
                const SizedBox(height: 15),

                if (widget.taskToEdit == null) ...[
                  const SizedBox(height: 15),

                  FormBuilderCheckbox(
                    name: 'isExported',
                    initialValue: false,
                    title: const Text('Exporter vers Supabase (Cloud)'),
                    activeColor: Colors.blue,
                  ),

                  const SizedBox(height: 10),

                  FormBuilderTextField(
                    name: 'shared_with',
                    decoration: const InputDecoration(
                      labelText: 'Partager avec (pseudos séparés par une virgule)',
                      hintText: 'ex: Alice, Bob, Charlie',
                      prefixIcon: Icon(Icons.people),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ] else ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      "Les options d'export et de partage ne sont modifiables qu'à la création.",
                      style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  onPressed: () {
                    if (_formKey.currentState?.saveAndValidate() ?? false) {
                      final formValues = _formKey.currentState!.value;
                      final currentPseudo = context
                          .read<SettingViewModel>()
                          .currentPseudo;

                      if (widget.taskToEdit != null) {
                        Task updatedTask = Task(
                          id: widget.taskToEdit!.id,
                          title: formValues['title'],
                          description: formValues['description'],
                          tags: widget.taskToEdit!.tags,
                          nbhours: (formValues['nbhours'] as int),
                          difficulty: (formValues['difficulty'] as double)
                              .toInt(),
                          isExported: widget.taskToEdit!.isExported,
                          owner: widget.taskToEdit!.owner,
                          sharedWith: widget.taskToEdit!.sharedWith,
                        );
                        context.read<TaskViewModel>().updateTask(updatedTask);
                      } else {
                        String sharedRaw = formValues['shared_with'] ?? '';
                        List<String> sharedList = sharedRaw.isNotEmpty
                            ? sharedRaw.split(',').map((e) => e.trim()).toList()
                            : [];

                        Task newTask = Task(
                          id: DateTime
                              .now()
                              .millisecondsSinceEpoch,
                          title: formValues['title'],
                          description: formValues['description'] ?? '',
                          tags: ['Nouveau'],
                          nbhours: (formValues['nbhours'] as int),
                          difficulty: (formValues['difficulty'] as double)
                              .toInt(),
                          isExported: formValues['isExported'] ?? false,
                          owner: currentPseudo,
                          sharedWith: sharedList,
                        );
                        context.read<TaskViewModel>().addTask(newTask);
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEditing ? "Modifier" : "Ajouter", style: const TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}