import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import '../models/ruso_data.dart';

const String _seedAssetPath = 'assets/ruso_progreso.json';
const String _localFileName = 'ruso_data.json';

/// Fuente única de los datos de ruso. Las pantallas escuchan [dataNotifier]
/// con un ValueListenableBuilder para refrescarse cuando el JSON cambia.
class RusoRepository {
  RusoRepository._();
  static final RusoRepository instance = RusoRepository._();

  final dataNotifier = ValueNotifier<RusoData?>(null);

  Future<File> _localFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_localFileName');
  }

  /// Copia el JSON semilla al almacenamiento local si aún no existe, y carga
  /// los datos en memoria. Se llama una vez al iniciar la app.
  Future<void> init() async {
    final file = await _localFile();
    if (!await file.exists()) {
      final seed = await rootBundle.loadString(_seedAssetPath);
      await file.writeAsString(seed);
    }
    await reloadFromDisk();
  }

  Future<void> reloadFromDisk() async {
    final file = await _localFile();
    final raw = await file.readAsString();
    dataNotifier.value = RusoData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Valida y guarda un nuevo JSON (desde GitHub o import manual).
  /// Lanza una excepción si el texto no es un JSON válido con la forma esperada.
  Future<RusoData> saveJsonString(String jsonText) async {
    final parsed = RusoData.fromJson(jsonDecode(jsonText) as Map<String, dynamic>);
    final file = await _localFile();
    await file.writeAsString(jsonText);
    dataNotifier.value = parsed;
    return parsed;
  }

  Future<String> currentJsonPath() async => (await _localFile()).path;
}
