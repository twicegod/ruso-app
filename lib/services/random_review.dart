import 'dart:math';

import '../models/ruso_data.dart';

/// Elige un ítem al azar de todas las categorías del JSON y arma
/// un mensaje de repaso en español, listo para mostrar en una notificación.
String pickRandomReviewMessage(RusoData data, {Random? random}) {
  final rnd = random ?? Random();

  final categorias = <String>[
    if (data.alfabeto.isNotEmpty) 'alfabeto',
    if (data.letrasTramposas.isNotEmpty) 'letras_tramposas',
    if (data.vocabulario.isNotEmpty) 'vocabulario',
    if (data.saludosYCortesia.isNotEmpty) 'saludos',
    if (data.frasesEncadenadas.isNotEmpty) 'frases',
    if (data.silabasPracticadas.isNotEmpty) 'silabas',
    if (data.reglaAcento.cambiosPrincipales.isNotEmpty ||
        data.reglaAcento.notaImportante.isNotEmpty ||
        data.reglaAcento.notaEscritura.isNotEmpty)
      'regla_acento',
    if (data.reglasExtra.isNotEmpty) 'reglas_extra',
  ];

  if (categorias.isEmpty) return '¡Agrega vocabulario para empezar a repasar!';

  final categoria = categorias[rnd.nextInt(categorias.length)];

  switch (categoria) {
    case 'alfabeto':
      final letra = data.alfabeto[rnd.nextInt(data.alfabeto.length)];
      return "¿Cómo suena la letra ${letra.mayus} ${letra.minus}? → '${letra.sonido}' "
          "(${letra.tipo}): ${letra.ejemplo}";

    case 'letras_tramposas':
      final t = data.letrasTramposas[rnd.nextInt(data.letrasTramposas.length)];
      return "¡Ojo! ${t.letra} parece '${t.parece}' pero en ruso es ${t.es}";

    case 'vocabulario':
      final v = data.vocabulario[rnd.nextInt(data.vocabulario.length)];
      return _vocabMessage(v, rnd);

    case 'saludos':
      final v = data.saludosYCortesia[rnd.nextInt(data.saludosYCortesia.length)];
      return _vocabMessage(v, rnd);

    case 'frases':
      final v = data.frasesEncadenadas[rnd.nextInt(data.frasesEncadenadas.length)];
      return "¿Qué significa '${v.ruso}' (${v.sonido})? → ${v.significado}";

    case 'silabas':
      final letras = data.silabasPracticadas.keys.toList();
      final letra = letras[rnd.nextInt(letras.length)];
      final silabas = data.silabasPracticadas[letra]!;
      return "Sílabas con $letra: ${silabas.join(', ')}";

    case 'regla_acento':
      final notas = <String>[
        if (data.reglaAcento.reglaDeOro.isNotEmpty) data.reglaAcento.reglaDeOro,
        ...data.reglaAcento.cambiosPrincipales,
        if (data.reglaAcento.notaImportante.isNotEmpty) data.reglaAcento.notaImportante,
        if (data.reglaAcento.notaEscritura.isNotEmpty) data.reglaAcento.notaEscritura,
      ];
      return notas[rnd.nextInt(notas.length)];

    case 'reglas_extra':
      final regla = data.reglasExtra[rnd.nextInt(data.reglasExtra.length)];
      return '${regla.titulo}: ${regla.descripcion}';

    default:
      return '¡Sigue practicando ruso!';
  }
}

String _vocabMessage(VocabularioItem v, Random rnd) {
  if (rnd.nextBool()) {
    return "¿Cómo se dice '${v.significado}' en ruso? → ${v.ruso} (${v.sonido})";
  }
  return "¿Qué significa '${v.ruso}' (${v.sonido})? → ${v.significado}";
}
