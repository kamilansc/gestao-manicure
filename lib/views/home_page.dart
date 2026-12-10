import 'package:flutter/material.dart';
import 'package:gestao_manicure/views/procedimentos_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'atendimentos_page.dart';
import 'despesas_page.dart';
import 'perfil_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Abas do BottomNavigationBar, na mesma ordem dos itens:
  // 0 = Dia (Agenda), 1 = Procedimentos, 2 = Despesas, 3 = Perfil.
  static const _paginas = <Widget>[
    AtendimentosPage(), // 0
    ProcedimentosPage(), // 1
    DespesasPage(), // 2
    PerfilPage(), // 3
  ];

  static const _indiceAgenda = 0;

  int _indiceSelecionado = _indiceAgenda;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _indiceSelecionado, children: _paginas),
      bottomNavigationBar: BottomNavigationBar(
        selectedLabelStyle: const TextStyle(fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        currentIndex: _indiceSelecionado,
        selectedItemColor: const Color.fromARGB(255, 252, 108, 133),
        type: BottomNavigationBarType.fixed,
        onTap: (indice) {
          setState(() {
            _indiceSelecionado = indice;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.access_time), label: 'Dia'),
          BottomNavigationBarItem(
            icon: Icon(LucideIcons.sparkle),
            label: 'Procedimentos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sell_outlined),
            label: 'Despesas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
