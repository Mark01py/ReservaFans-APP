import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';
import '../models/usuario.dart';
import '../services/api_client.dart';
import '../services/reservafans_api.dart';

/// Estado de autenticacao. A sessao (token + usuario) fica salva com
/// shared_preferences, entao o usuario continua logado ao fechar e reabrir o app.
class AuthState extends ChangeNotifier {
  static const _tokenKey = 'rf_token';
  static const _userKey = 'rf_user';

  static const FlutterSecureStorage _secureStorage =
    FlutterSecureStorage();

  final ReservaFansApi _api = ReservaFansApi();
  Usuario? usuario;

  bool get logado => usuario != null;
  bool get isAdmin => usuario?.isAdmin ?? false;


Future<void> init() async {
  await ApiConfig.load();

  final prefs = await SharedPreferences.getInstance();
  final userJson = prefs.getString(_userKey);

  // Primeiro procura o token no armazenamento seguro.
  String? token = await _secureStorage.read(key: _tokenKey);

  // Migração automática de sessões antigas.
  if (token == null) {
    final tokenAntigo = prefs.getString(_tokenKey);

    if (tokenAntigo != null) {
      await _secureStorage.write(
        key: _tokenKey,
        value: tokenAntigo,
      );

      await prefs.remove(_tokenKey);
      token = tokenAntigo;
    }
  }

  if (token != null && userJson != null) {
    try {
      ApiClient.instance.token = token;

      usuario = Usuario.fromJson(
        jsonDecode(userJson) as Map<String, dynamic>,
      );

      // Confirma no servidor que a sessão salva ainda é válida.
      final atual = await _api.perfil();
      usuario = atual;

      await prefs.setString(
        _userKey,
        jsonEncode(atual.toJson()),
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) await _limpar();
    } catch (_) {
      await _limpar();
    }
  }

  ApiClient.instance.onUnauthorized = () {
    if (logado) logout();
  };

  notifyListeners();
}



Future<void> login(String email, String senha) async {
  final r = await _api.login(email.trim(), senha);

  ApiClient.instance.token = r.token;
  usuario = r.usuario;

  // Token armazenado de forma segura.
  await _secureStorage.write(
    key: _tokenKey,
    value: r.token,
  );

  // Dados do usuário continuam no SharedPreferences.
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(
    _userKey,
    jsonEncode(r.usuario.toJson()),
  );

  notifyListeners();
}


  Future<void> logout() async {
    await _limpar();
    notifyListeners();
  }


Future<void> _limpar() async {
  ApiClient.instance.token = null;
  usuario = null;

  // Remove o token do armazenamento seguro.
  await _secureStorage.delete(key: _tokenKey);

  final prefs = await SharedPreferences.getInstance();

  // Remove também eventual token antigo.
  await prefs.remove(_tokenKey);
  await prefs.remove(_userKey);
}
}
