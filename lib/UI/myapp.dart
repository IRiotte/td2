import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:td2/UI/add_task.dart';
import 'package:td2/UI/ecransettings.dart';
import 'package:td2/UI/ecran1.dart';
import 'package:td2/UI/ecran2.dart';
import 'package:td2/UI/ecran3.dart';
import 'package:td2/UI/mytheme.dart';
import 'package:td2/viewmodels/setting_view_model.dart';
import 'package:td2/viewmodels/task_view_model.dart';

class TD2App extends StatelessWidget {
  const TD2App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) {
          return SettingViewModel();
        }),
        ChangeNotifierProvider(create: (_) {
          TaskViewModel taskViewModel = TaskViewModel();
          ChangeNotifierProvider(create: (_) => TaskViewModel());
          return taskViewModel;
        })
      ],
      child: Consumer<SettingViewModel>(
        builder: (context, SettingViewModel notifier, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: notifier.isDark ? MyTheme.dark() : MyTheme.light(),
            title: 'TD2',
            home: const TD2Home(),
          );
        },
      ),
    );
  }
}

class TD2Home extends StatefulWidget {
  const TD2Home({super.key});

  @override
  State<TD2Home> createState() => _TD2HomeState();
}

class _TD2HomeState extends State<TD2Home> {
  int _selectedIndex = 0;

  List<Widget> pages = [
    ScreenOne(),
    ScreenTwo(),
    const ScreenThree(),
    const EcranSettings(),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final settingVM = context.read<SettingViewModel>();
      final taskVM = context.read<TaskViewModel>();

      if (settingVM.currentPseudo.isEmpty) {
        await _afficherPopupPseudo();
      }

      final pseudo = settingVM.currentPseudo;

      if (pseudo.isNotEmpty) {
        print("Chargement des tâches pour : $pseudo");
        await taskVM.initTasks(pseudo);
      }
    });
  }

  Future<void> _verifierEtDemanderPseudo() async {
    final settingViewModel = context.read<SettingViewModel>();

    await Future.delayed(const Duration(milliseconds: 500));

    if (settingViewModel.currentPseudo.isEmpty) {
      _afficherPopupPseudo();
    }
  }

  Future<void> _afficherPopupPseudo() {
    final TextEditingController pseudoController = TextEditingController();
    bool isLoading = false;
    String errorMessage = '';

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setStatePopup) {
              return AlertDialog(
                title: const Text('Bienvenue !'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Choisissez un pseudo unique pour partager des tâches avec vos amis :'),
                    const SizedBox(height: 15),
                    TextField(
                      controller: pseudoController,
                      decoration: InputDecoration(
                        labelText: 'Votre Pseudo',
                        border: const OutlineInputBorder(),
                        errorText: errorMessage.isNotEmpty ? errorMessage : null,
                      ),
                    ),
                    if (isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 15.0),
                        child: CircularProgressIndicator(),
                      )
                  ],
                ),
                actions: [
                  ElevatedButton(
                    onPressed: isLoading ? null : () async {
                      setStatePopup(() {
                        isLoading = true;
                        errorMessage = '';
                      });

                      final pseudo = pseudoController.text;
                      final settings = context.read<SettingViewModel>();

                      bool success = await settings.setPseudo(pseudo);

                      if (success) {
                        Navigator.of(context).pop();
                      } else {
                        setStatePopup(() {
                          isLoading = false;
                          errorMessage = 'Ce pseudo est invalide ou déjà pris.';
                        });
                      }
                    },
                    child: const Text('Valider'),
                  ),
                ],
              );
            }
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TD2', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: pages[_selectedIndex],

      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => const AddTask(),
          ));
        },
        child: const Icon(Icons.add),
      )
          : const SizedBox.shrink(),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.fingerprint), label: "Ecran 1"),
          BottomNavigationBarItem(icon: Icon(Icons.add_shopping_cart), label: "Ecran 2"),
          BottomNavigationBarItem(icon: Icon(Icons.bug_report), label: "Ecran 3"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}