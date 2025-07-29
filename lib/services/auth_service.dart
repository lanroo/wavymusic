import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  late final SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  Future<void> deleteAccount(NavigatorState navigator) async {
    try {
      // Simula uma chamada de API
      await Future.delayed(const Duration(seconds: 1));

      // Limpa todos os dados do usuário
      await _prefs.clear();

      // Em produção, aqui faria:
      // 1. Chamada para o backend para excluir a conta
      // 2. Revogar tokens de acesso
      // 3. Limpar cache local
      // 4. Desconectar de serviços de streaming
      // 5. Remover dados do dispositivo

      // Navega para a tela inicial e limpa a stack
      navigator.pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      rethrow;
    }
  }
} 