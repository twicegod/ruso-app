import 'dart:math';

import '../models/ruso_data.dart';

/// Un reto de escritura: hay que escribir [answer] usando el teclado ruso
/// para que coincida con lo pedido en [prompt].
class PracticeChallenge {
  final String prompt;
  final String answer;

  PracticeChallenge({required this.prompt, required this.answer});
}

PracticeChallenge generatePracticeChallenge(RusoData data, {Random? random}) {
  final rnd = random ?? Random();

  final puedeVocab = data.vocabulario.isNotEmpty;
  final puedeSilabas = data.silabasPracticadas.isNotEmpty;

  if (!puedeVocab && !puedeSilabas) {
    return PracticeChallenge(prompt: 'Agrega vocabulario para practicar', answer: '');
  }

  final usarVocab = puedeVocab && (!puedeSilabas || rnd.nextBool());

  if (usarVocab) {
    final v = data.vocabulario[rnd.nextInt(data.vocabulario.length)];
    return PracticeChallenge(
      prompt: "Escribe en ruso: '${v.significado}'",
      answer: v.ruso.trim().toLowerCase(),
    );
  }

  final consonantes = data.silabasPracticadas.keys.toList();
  final consonante = consonantes[rnd.nextInt(consonantes.length)];
  final silabas = data.silabasPracticadas[consonante]!;
  final entry = silabas[rnd.nextInt(silabas.length)];
  final partes = entry.split('=');
  final cirilico = partes.first.trim();
  final vocal = cirilico.length > 1 ? cirilico.substring(1) : '';

  return PracticeChallenge(
    prompt: 'Une estas letras: $consonante + $vocal',
    answer: cirilico.toLowerCase(),
  );
}
