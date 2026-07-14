import 'package:flutter/material.dart';

import '../models/ruso_data.dart';
import '../services/ruso_repository.dart';
import 'ajustes_screen.dart';
import 'alfabeto_tab.dart';
import 'inicio_tab.dart';
import 'teclado_screen.dart';
import 'vocabulario_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<RusoData?>(
      valueListenable: RusoRepository.instance.dataNotifier,
      builder: (context, data, _) {
        if (data == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final tabs = [
          InicioTab(data: data),
          VocabularioTab(data: data),
          AlfabetoTab(data: data),
          const TecladoScreen(),
          const AjustesScreen(),
        ];
        return Scaffold(
          body: IndexedStack(index: _index, children: tabs),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.style_outlined), label: 'Inicio'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Vocabulario'),
              NavigationDestination(icon: Icon(Icons.abc), label: 'Alfabeto'),
              NavigationDestination(icon: Icon(Icons.keyboard_outlined), label: 'Teclado'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Ajustes'),
            ],
          ),
        );
      },
    );
  }
}
