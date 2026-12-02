import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/auth_state.dart';

class ReservaFansApp extends StatefulWidget {
  final AuthState auth;
  const ReservaFansApp({super.key, required this.auth});

  @override
  State<ReservaFansApp> createState() => _ReservaFansAppState();
}

class _ReservaFansAppState extends State<ReservaFansApp> {
  final _navKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_aoMudarSessao);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_aoMudarSessao);
    super.dispose();
  }

  // Ao sair (ou se a sessao expirar), fecha telas empilhadas e volta ao login.
  void _aoMudarSessao() {
    if (!widget.auth.logado) {
      _navKey.currentState?.popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    const azul = Color(0xFF2457A7);
    const azulEscuro = Color(0xFF173B70);
    const destaque = Color(0xFFF2A93B);

    final esquema = ColorScheme.fromSeed(
      seedColor: azul,
      brightness: Brightness.light,
    ).copyWith(
      primary: azul,
      onPrimary: Colors.white,
      secondary: destaque,
      onSecondary: const Color(0xFF382400),
      surface: Colors.white,
    );

    return MaterialApp(
      title: 'ReservaFans',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navKey,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: esquema,
        scaffoldBackgroundColor: const Color(0xFFF4F7FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: azulEscuro,
          elevation: 0,
          centerTitle: false,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: azulEscuro,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shadowColor: const Color(0xFF173B70).withValues(alpha: 0.07),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE7EDF6)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFD),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE5F1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFDCE5F1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: azul, width: 1.8),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFB3261E)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 52),
            backgroundColor: azul,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: azul.withValues(alpha: 0.12),
          elevation: 8,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selecionado = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selecionado ? FontWeight.w700 : FontWeight.w500,
              color: selecionado ? azul : const Color(0xFF68758A),
            );
          }),
        ),
        dividerTheme: const DividerThemeData(color: Color(0xFFE8EDF5)),
      ),
      home: ListenableBuilder(
        listenable: widget.auth,
        builder: (context, _) => widget.auth.logado
            ? HomeShell(key: ValueKey(widget.auth.usuario!.id), auth: widget.auth)
            : LoginScreen(auth: widget.auth),
      ),
    );
  }
}
