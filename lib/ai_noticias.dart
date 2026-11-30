import 'dart:convert';
import 'package:http/http.dart' as http;

/// Endereço e token do worker que gera notícias com Gemini.
/// Passe via: flutter run --dart-define=AI_TOKEN=... (a chave do Gemini fica só no worker).
const aiUrl = String.fromEnvironment('AI_URL', defaultValue: 'https://allumni-noticias.battler982.workers.dev');
const aiToken = String.fromEnvironment('AI_TOKEN');

class NoticiaGerada {
  const NoticiaGerada(this.titulo, this.resumo, this.conteudo);
  final String titulo, resumo, conteudo;
}

Future<NoticiaGerada> gerarNoticia(String tema) async {
  if (aiToken.isEmpty) {
    throw Exception('AI_TOKEN não configurado. Rode o app com --dart-define=AI_TOKEN=<token>.');
  }
  final res = await http
      .post(
        Uri.parse(aiUrl),
        headers: {'Content-Type': 'application/json', 'X-App-Token': aiToken},
        body: jsonEncode({'tema': tema}),
      )
      .timeout(const Duration(seconds: 60));
  final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  if (res.statusCode != 200) throw Exception(data['error'] ?? 'Erro ${res.statusCode}');
  return NoticiaGerada(
    (data['titulo'] ?? '').toString(),
    (data['resumo'] ?? '').toString(),
    (data['conteudo'] ?? '').toString(),
  );
}
