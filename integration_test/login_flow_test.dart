import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:reservafans_app/app.dart';
import 'package:reservafans_app/state/auth_state.dart';

/// Teste de ponta a ponta do login usando uma conta de avaliacao da API.
///
/// Execute informando credenciais de teste por --dart-define. Nao armazene
/// senhas no repositorio nem utilize contas pessoais neste teste.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const email = String.fromEnvironment('RESERVAFANS_TEST_EMAIL');
  const senha = String.fromEnvironment('RESERVAFANS_TEST_PASSWORD');

  testWidgets(
    'realiza login na API e acessa a area autenticada',
    (tester) async {
      final auth = AuthState();
      await auth.init();

      // Garante que o teste sempre comece pela tela de login, mesmo que
      // exista uma sessao anterior salva no dispositivo de avaliacao.
      if (auth.logado) {
        await auth.logout();
      }

      await tester.pumpWidget(ReservaFansApp(auth: auth));

      expect(find.text('Acesse sua conta'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('login_email')),
        email,
      );
      await tester.enterText(
        find.byKey(const ValueKey('login_password')),
        senha,
      );
      await tester.tap(find.byKey(const ValueKey('login_submit')));

      await tester.pump();
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(auth.logado, isTrue);
      expect(find.byKey(const ValueKey('home_shell')), findsOneWidget);
      expect(find.text('Catálogo'), findsOneWidget);
    },
    skip: email.isEmpty || senha.isEmpty
        ? 'Informe RESERVAFANS_TEST_EMAIL e RESERVAFANS_TEST_PASSWORD por --dart-define.'
        : false,
  );
}
