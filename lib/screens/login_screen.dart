import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../services/api_client.dart';
import '../state/auth_state.dart';
import '../utils/validators.dart';
import '../widgets/error_view.dart';

class LoginScreen extends StatefulWidget {
  final AuthState auth;
  const LoginScreen({super.key, required this.auth});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _entrando = false;
  bool _ocultar = true;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _entrando = true;
      _erro = null;
    });
    try {
      await widget.auth.login(_email.text, _senha.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _erro = e.message);
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

  Future<void> _configurarServidor() async {
    final controller = TextEditingController(text: ApiConfig.baseUrl);
    final formKey = GlobalKey<FormState>();
    final salvou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Servidor da API'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: controller,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Endereço da API'),
                validator: Validators.urlServidor,
              ),
              const SizedBox(height: 8),
              const Text(
                'Servidor de producao:\n'
                'https://reservafans-api-production.up.railway.app/api\n\n'
                'O endereco pode ser alterado manualmente, se necessario.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ApiConfig.reset();
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Padrão'),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await ApiConfig.save(controller.text);
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (salvou == true && mounted) {
      showSnack(context, 'Servidor: ${ApiConfig.baseUrl}');
    }
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const azul = Color(0xFF2457A7);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEAF1FC), Color(0xFFF7F9FD), Color(0xFFF4F7FC)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  margin: EdgeInsets.zero,
                  elevation: 5,
                  shadowColor: const Color(0xFF173B70).withValues(alpha: 0.10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                    side: const BorderSide(color: Color(0xFFE5ECF6)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 34, 28, 22),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 104,
                              height: 104,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0F5FD),
                                borderRadius: BorderRadius.circular(26),
                              ),
                              child: Image.asset('assets/icon/app_icon.png', fit: BoxFit.contain),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'ReservaFans',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.7,
                                  color: const Color(0xFF173B70),
                                ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Seu espaço, sua reserva.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF68758A),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 30),
                          const Text(
                            'Acesse sua conta',
                            style: TextStyle(
                              color: Color(0xFF24344D),
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Entre para consultar e gerenciar suas reservas.',
                            style: TextStyle(color: Color(0xFF778398), fontSize: 13),
                          ),
                          const SizedBox(height: 20),
                          if (_erro != null) ...[
                            ErrorBanner(_erro!),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              prefixIcon: Icon(Icons.mail_outline_rounded),
                            ),
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _senha,
                            obscureText: _ocultar,
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _ocultar ? 'Mostrar senha' : 'Ocultar senha',
                                icon: Icon(_ocultar ? Icons.visibility : Icons.visibility_off),
                                onPressed: () => setState(() => _ocultar = !_ocultar),
                              ),
                            ),
                            validator: Validators.senha,
                            onFieldSubmitted: (_) => _entrar(),
                          ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: _entrando ? null : _entrar,
                            child: _entrando
                                ? const SizedBox(
                                    height: 21,
                                    width: 21,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text('Entrar'),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward_rounded, size: 19),
                                    ],
                                  ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _configurarServidor,
                            icon: const Icon(Icons.tune_rounded, size: 18),
                            label: const Text('Configurar servidor'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
