import 'package:http/http.dart' as http;

import '../models/ruso_data.dart';
import 'ruso_repository.dart';

/// Descarga el JSON desde una raw URL de GitHub y lo guarda como la
/// nueva fuente de datos local.
class GithubSyncService {
  Future<RusoData> syncFromUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.isAbsolute) {
      throw const FormatException('La URL no es válida.');
    }

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('El servidor respondió ${response.statusCode}.');
    }

    return RusoRepository.instance.saveJsonString(response.body);
  }
}
