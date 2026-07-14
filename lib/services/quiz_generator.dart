import 'dart:math';

import '../models/ruso_data.dart';

/// Una tarjeta de repaso en 3 etapas: pregunta -> respuesta corta -> detalle.
class QuizCard {
  final String pregunta;
  final String respuestaCorta;
  final String? detalle;

  QuizCard({required this.pregunta, required this.respuestaCorta, this.detalle});
}

QuizCard generateQuizCard(RusoData data, {Random? random}) {
  final rnd = random ?? Random();

  final categorias = <String>[
    if (data.alfabeto.isNotEmpty) 'alfabeto',
    if (data.letrasTramposas.isNotEmpty) 'letras_tramposas',
    if (data.vocabulario.isNotEmpty) 'vocabulario',
    if (data.silabasPracticadas.isNotEmpty) 'silabas',
    if (data.reglaAcento.cambiosPrincipales.isNotEmpty ||
        data.reglaAcento.notaImportante.isNotEmpty ||
        data.reglaAcento.notaEscritura.isNotEmpty)
      'regla_acento',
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
      if (rnd.nextBool()) {
        return QuizCard(
          pregunta: "¿Cómo se dice '${v.significado}' en ruso?",
          respuestaCorta: '${v.ruso} (${v.sonido})',
        );
      }
      return QuizCard(
        pregunta: "¿Qué significa '${v.ruso}' (${v.sonido})?",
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

    default:
      return QuizCard(pregunta: '¡Sigue practicando ruso!', respuestaCorta: '');
  }
}
