import 'package:flutter/material.dart';
import 'package:gestao_manicure/views/procedimentos_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:gestao_manicure/controllers/auth_controller.dart';

import 'atendimentos_page.dart';
import 'despesas_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Abas do BottomNavigationBar, na mesma ordem dos itens:
  // 0 = Dia (Agenda), 1 = Procedimentos, 2 = Despesas, 3 = Sair.
  static const _paginas = <Widget>[
    AtendimentosPage(), // 0
    ProcedimentosPage(), // 1
    DespesasPage(), // 2
  ];

  static const _indiceAgenda = 0;
  // "Sair" fica logo depois da última página e não abre tela: apenas desloga.
  static const _indiceSair = 3;

  final AuthController _authController = AuthController();
  int _indiceSelecionado = _indiceAgenda;

  /// Desloga o usuário. O main.dart escuta o estado de autenticação
  /// e troca automaticamente para a tela de login.
  Future<void> _sair() async {
    Navigator.of(context).popUntil((rota) => rota.isFirst);
    await _authController.sair();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _indiceSelecionado, children: _paginas),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceSelecionado,
        selectedItemColor: const Color.fromARGB(255, 252, 108, 133),
        type: BottomNavigationBarType.fixed,
        onTap: (indice) {
          if (indice == _indiceSair) {
            _sair();
            return;
          }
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
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Sair'),
        ],
      ),
    );
  }
}
