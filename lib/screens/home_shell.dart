import 'package:flutter/material.dart';

import '../state/auth_state.dart';
import '../widgets/error_view.dart';
import 'admin_dashboard_screen.dart';
import 'admin_resources_screen.dart';
import 'admin_returns_screen.dart';
import 'catalog_screen.dart';
import 'my_reservations_screen.dart';

/// Estrutura principal: abas diferentes para usuario e administrador (niveis de acesso).
class HomeShell extends StatefulWidget {
  final AuthState auth;
  const HomeShell({super.key, required this.auth});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  List<NavigationDestination> get _destinos => widget.auth.isAdmin
      ? const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Painel'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2_rounded), label: 'Recursos'),
          NavigationDestination(icon: Icon(Icons.assignment_return_outlined), selectedIcon: Icon(Icons.assignment_return_rounded), label: 'Devoluções'),
        ]
      : const [
          NavigationDestination(icon: Icon(Icons.search_rounded), selectedIcon: Icon(Icons.search), label: 'Catálogo'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note_rounded), label: 'Minhas reservas'),
        ];

  Widget get _pagina {
    if (widget.auth.isAdmin) {
      switch (_indice) {
        case 1:
          return const AdminResourcesScreen();
        case 2:
          return const AdminReturnsScreen();
        default:
          return const AdminDashboardScreen();
      }
    }
    return _indice == 1 ? const MyReservationsScreen() : const CatalogScreen();
  }

  Future<void> _sair() async {
    final ok = await confirmar(context, 'Sair', 'Deseja sair da sua conta?');
    if (ok) await widget.auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.auth.usuario!;
    return Scaffold(
      key: const ValueKey('home_shell'),
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FC),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Image.asset('assets/icon/app_icon.png', fit: BoxFit.contain),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('ReservaFans'),
                Text(
                  widget.auth.isAdmin ? 'PAINEL ADMINISTRATIVO' : 'ÁREA DO USUÁRIO',
                  style: const TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF7C8BA2),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FC),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_circle_outlined, size: 17, color: Color(0xFF2457A7)),
                    const SizedBox(width: 5),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 105),
                      child: Text(
                        u.nome.split(' ').first,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF24436F),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _sair,
          ),
          const SizedBox(width: 6),
        ],
      ),
      // Sem IndexedStack: cada aba e recriada ao ser aberta e busca dados atualizados na API.
      body: _pagina,
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: _destinos,
      ),
    );
  }
}
