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
        notaImportante: json['nota_importante'] ?? '',
        notaEscritura: json['nota_escritura'] ?? '',
      );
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
  final List<AlfabetoLetra> alfabeto;
  final List<LetraTramposa> letrasTramposas;
  final ReglaAcento reglaAcento;
  final List<VocabularioItem> vocabulario;
  final Map<String, List<String>> silabasPracticadas;

  RusoData({
    required this.curso,
    required this.fecha,
    required this.alfabeto,
    required this.letrasTramposas,
    required this.reglaAcento,
    required this.vocabulario,
    required this.silabasPracticadas,
  });

  factory RusoData.fromJson(Map<String, dynamic> json) {
    final silabas = <String, List<String>>{};
    final rawSilabas = json['silabas_practicadas'] as Map<String, dynamic>? ?? {};
    for (final entry in rawSilabas.entries) {
      silabas[entry.key] = List<String>.from(entry.value ?? []);
    }

    return RusoData(
      curso: json['curso'] ?? '',
      fecha: json['fecha'] ?? '',
      alfabeto: (json['alfabeto'] as List<dynamic>? ?? [])
          .map((e) => AlfabetoLetra.fromJson(e as Map<String, dynamic>))
          .toList(),
      letrasTramposas: (json['letras_tramposas'] as List<dynamic>? ?? [])
          .map((e) => LetraTramposa.fromJson(e as Map<String, dynamic>))
          .toList(),
      reglaAcento: ReglaAcento.fromJson(
          json['regla_del_acento'] as Map<String, dynamic>? ?? {}),
      vocabulario: (json['vocabulario'] as List<dynamic>? ?? [])
          .map((e) => VocabularioItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      silabasPracticadas: silabas,
    );
  }
}
