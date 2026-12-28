import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

/// Client for the free Cloudflare API.
/// Set BALadeira_API_BASE_URL at build time after the Worker is deployed.
class BaladeiraApiService {
  BaladeiraApiService._();

  static const String _baseUrl = String.fromEnvironment(
    'BALADEIRA_API_BASE_URL',
    defaultValue: '',
  );

  static Future<Map<String, dynamic>> createOrLoadProfile(User user) async {
    if (_baseUrl.isEmpty) {
      throw StateError(
        'Servidor ainda não conectado. A URL da API será configurada após a implantação gratuita.',
      );
    }

    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError('Não foi possível validar sua sessão Google.');
    }

    final response = await http.post(
      Uri.parse('$_baseUrl/v1/profile'),
      headers: {
        'authorization': 'Bearer $token',
        'content-type': 'application/json',
      },
    );

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Resposta inválida do servidor.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        decoded['message'] as String? ??
            'Não foi possível criar ou carregar seu perfil.',
      );
    }

    final profile = decoded['profile'];
    if (profile is! Map<String, dynamic>) {
      throw const FormatException('O servidor não retornou o perfil.');
    }
    return profile;
  }
}
