class AlfabetoLetra {
  final String mayus;
  final String minus;
  final String sonido;
  final String tipo;
  final String ejemplo;

  AlfabetoLetra({
    required this.mayus,
    required this.minus,
    required this.sonido,
    required this.tipo,
    required this.ejemplo,
  });

  factory AlfabetoLetra.fromJson(Map<String, dynamic> json) => AlfabetoLetra(
        mayus: json['mayus'] ?? '',
        minus: json['minus'] ?? '',
        sonido: json['sonido'] ?? '',
        tipo: json['tipo'] ?? '',
        ejemplo: json['ejemplo'] ?? '',
      );
}

class LetraTramposa {
  final String letra;
  final String parece;
  final String es;

  LetraTramposa({required this.letra, required this.parece, required this.es});

  factory LetraTramposa.fromJson(Map<String, dynamic> json) => LetraTramposa(
        letra: json['letra'] ?? '',
        parece: json['parece'] ?? '',
        es: json['es'] ?? '',
      );
}

class ReglaAcento {
  final String reglaDeOro;
  final List<String> cambiosPrincipales;
  final String notaImportante;
  final String notaEscritura;

  ReglaAcento({
    required this.reglaDeOro,
    required this.cambiosPrincipales,
    required this.notaImportante,
    required this.notaEscritura,
  });

  factory ReglaAcento.fromJson(Map<String, dynamic> json) => ReglaAcento(
        reglaDeOro: json['regla_de_oro'] ?? '',
        cambiosPrincipales: List<String>.from(json['cambios_principales'] ?? []),
        // "nota_importante" es el nombre viejo del campo; "nota_acento" el nuevo.
        notaImportante: json['nota_importante'] ?? json['nota_acento'] ?? '',
        notaEscritura: json['nota_escritura'] ?? '',
      );
}

/// Una regla gramatical genérica (además de la del acento), como el signo
/// blando, los casos gramaticales, etc. El JSON puede seguir agregando más
/// de estas con el tiempo, por eso el parseo es flexible con los nombres
/// de campo en vez de una lista fija.
class NotaGramatical {
  final String titulo;
  final String descripcion;
  final List<String> ejemplos;
  final String nota;

  NotaGramatical({
    required this.titulo,
    required this.descripcion,
    required this.ejemplos,
    required this.nota,
  });

  static const _tituloOverrides = {
    'signo_blando_Ь': 'Signo blando (Ь)',
    'casos_gramaticales': 'Casos gramaticales',
    'ser_estar_omitido': 'Ser/estar omitido',
    'genero_mi': 'Género de "mi"',
  };

  static String _humanizeKey(String key) {
    final override = _tituloOverrides[key];
    if (override != null) return override;
    final spaced = key.replaceAll('_', ' ');
    return spaced.isEmpty ? spaced : spaced[0].toUpperCase() + spaced.substring(1);
  }

  factory NotaGramatical.fromJson(String key, Map<String, dynamic> json) {
    final ejemplosRaw = json['ejemplos'] ?? (json['ejemplo'] != null ? [json['ejemplo']] : []);
    return NotaGramatical(
      titulo: _humanizeKey(key),
      descripcion: json['que_hace'] ?? json['que_son'] ?? json['regla'] ?? '',
      ejemplos: List<String>.from(ejemplosRaw),
      nota: json['nota'] ?? '',
    );
  }
}

class VocabularioItem {
  final String ruso;
  final String sonido;
  final String significado;

  VocabularioItem({required this.ruso, required this.sonido, required this.significado});

  factory VocabularioItem.fromJson(Map<String, dynamic> json) => VocabularioItem(
        ruso: json['ruso'] ?? '',
        sonido: json['sonido'] ?? '',
        significado: json['significado'] ?? '',
      );
}

class RusoData {
  final String curso;
  final String fecha;
  final String nivelActual;
  final Map<String, String> rutaAprendizaje;
  final List<AlfabetoLetra> alfabeto;
  final List<LetraTramposa> letrasTramposas;
  final ReglaAcento reglaAcento;
  final List<NotaGramatical> reglasExtra;
  final List<VocabularioItem> vocabulario;
  final List<VocabularioItem> saludosYCortesia;
  final List<VocabularioItem> frasesEncadenadas;
  final Map<String, List<String>> silabasPracticadas;

  RusoData({
    required this.curso,
    required this.fecha,
    required this.nivelActual,
    required this.rutaAprendizaje,
    required this.alfabeto,
    required this.letrasTramposas,
    required this.reglaAcento,
    required this.reglasExtra,
    required this.vocabulario,
    required this.saludosYCortesia,
    required this.frasesEncadenadas,
    required this.silabasPracticadas,
  });

  factory RusoData.fromJson(Map<String, dynamic> json) {
    final silabas = <String, List<String>>{};
    final rawSilabas = json['silabas_practicadas'] as Map<String, dynamic>? ?? {};
    for (final entry in rawSilabas.entries) {
      silabas[entry.key] = List<String>.from(entry.value ?? []);
    }

    final ruta = <String, String>{};
    final rawRuta = json['ruta_de_aprendizaje'] as Map<String, dynamic>? ?? {};
    for (final entry in rawRuta.entries) {
      ruta[entry.key] = entry.value?.toString() ?? '';
    }

    // "reglas" agrupa todo desde la actualizacion de niveles; en el JSON
    // original "regla_del_acento" vivia suelto en la raiz. Se soportan
    // ambas formas para no romper JSONs viejos que el usuario ya tenga.
    final reglasRaw = json['reglas'] as Map<String, dynamic>? ?? json;
    final reglaAcentoJson = reglasRaw['regla_del_acento'] as Map<String, dynamic>? ??
        json['regla_del_acento'] as Map<String, dynamic>? ??
        {};
    final reglasExtra = <NotaGramatical>[];
    reglasRaw.forEach((key, value) {
      if (key == 'regla_del_acento') return;
      if (value is Map<String, dynamic>) {
        reglasExtra.add(NotaGramatical.fromJson(key, value));
      }
    });

    List<VocabularioItem> parseVocabList(String key) =>
        (json[key] as List<dynamic>? ?? [])
            .map((e) => VocabularioItem.fromJson(e as Map<String, dynamic>))
            .toList();

    return RusoData(
      curso: json['curso'] ?? '',
      fecha: json['fecha'] ?? '',
      nivelActual: json['nivel_actual'] ?? '',
      rutaAprendizaje: ruta,
      alfabeto: (json['alfabeto'] as List<dynamic>? ?? [])
          .map((e) => AlfabetoLetra.fromJson(e as Map<String, dynamic>))
          .toList(),
      letrasTramposas: (json['letras_tramposas'] as List<dynamic>? ?? [])
          .map((e) => LetraTramposa.fromJson(e as Map<String, dynamic>))
          .toList(),
      reglaAcento: ReglaAcento.fromJson(reglaAcentoJson),
      reglasExtra: reglasExtra,
      vocabulario: parseVocabList('vocabulario'),
      saludosYCortesia: parseVocabList('saludos_y_cortesia'),
      frasesEncadenadas: parseVocabList('frases_encadenadas'),
      silabasPracticadas: silabas,
    );
  }
}
