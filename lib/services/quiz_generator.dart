import 'dart:math';

import '../models/ruso_data.dart';

/// Una tarjeta de repaso en 3 etapas: pregunta -> respuesta corta -> detalle.
class QuizCard {
  final String pregunta;
  final String respuestaCorta;
  final String? detalle;

  QuizCard({required this.pregunta, required this.respuestaCorta, this.detalle});
}

QuizCard _vocabCard(VocabularioItem v, Random rnd, {String etiqueta = 'ruso'}) {
  if (rnd.nextBool()) {
    return QuizCard(
      pregunta: "¿Cómo se dice '${v.significado}' en $etiqueta?",
      respuestaCorta: '${v.ruso} (${v.sonido})',
    );
  }
  return QuizCard(
    pregunta: "¿Qué significa '${v.ruso}' (${v.sonido})?",
    respuestaCorta: v.significado,
  );
}

QuizCard generateQuizCard(RusoData data, {Random? random}) {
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

  if (categorias.isEmpty) {
    return QuizCard(
      pregunta: '¡Agrega vocabulario para empezar a repasar!',
      respuestaCorta: '',
    );
  }

  final categoria = categorias[rnd.nextInt(categorias.length)];

  switch (categoria) {
    case 'alfabeto':
      final letra = data.alfabeto[rnd.nextInt(data.alfabeto.length)];
      return QuizCard(
        pregunta: "¿Cómo suena la letra ${letra.mayus} ${letra.minus}?",
        respuestaCorta: letra.sonido,
        detalle: '(${letra.tipo}): ${letra.ejemplo}',
      );

    case 'letras_tramposas':
      final t = data.letrasTramposas[rnd.nextInt(data.letrasTramposas.length)];
      return QuizCard(
        pregunta: "${t.letra} parece '${t.parece}'... ¿pero qué es realmente?",
        respuestaCorta: t.es,
      );

    case 'vocabulario':
      final v = data.vocabulario[rnd.nextInt(data.vocabulario.length)];
      return _vocabCard(v, rnd);

    case 'saludos':
      final v = data.saludosYCortesia[rnd.nextInt(data.saludosYCortesia.length)];
      return _vocabCard(v, rnd);

    case 'frases':
      final v = data.frasesEncadenadas[rnd.nextInt(data.frasesEncadenadas.length)];
      return QuizCard(
        pregunta: "¿Qué significa esta frase?\n'${v.ruso}' (${v.sonido})",
        respuestaCorta: v.significado,
      );

    case 'silabas':
      final letras = data.silabasPracticadas.keys.toList();
      final letra = letras[rnd.nextInt(letras.length)];
      final silabas = data.silabasPracticadas[letra]!;
      return QuizCard(
        pregunta: '¿Qué sílabas se practican con la letra $letra?',
        respuestaCorta: silabas.join(', '),
      );

    case 'regla_acento':
      final notas = <String>[
        if (data.reglaAcento.reglaDeOro.isNotEmpty) data.reglaAcento.reglaDeOro,
        ...data.reglaAcento.cambiosPrincipales,
        if (data.reglaAcento.notaImportante.isNotEmpty) data.reglaAcento.notaImportante,
        if (data.reglaAcento.notaEscritura.isNotEmpty) data.reglaAcento.notaEscritura,
      ];
      return QuizCard(
        pregunta: 'Repasa esta regla del acento:',
        respuestaCorta: notas[rnd.nextInt(notas.length)],
      );

    case 'reglas_extra':
      final regla = data.reglasExtra[rnd.nextInt(data.reglasExtra.length)];
      final detalleParts = <String>[
        ...regla.ejemplos,
        if (regla.nota.isNotEmpty) regla.nota,
      ];
      return QuizCard(
        pregunta: 'Repasa esta regla: ${regla.titulo}',
        respuestaCorta: regla.descripcion,
        detalle: detalleParts.isEmpty ? null : detalleParts.join('\n'),
      );

    default:
      return QuizCard(pregunta: '¡Sigue practicando ruso!', respuestaCorta: '');
  }
}
