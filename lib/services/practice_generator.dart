import 'dart:math';

import '../models/ruso_data.dart';

/// Un reto de escritura: hay que escribir [answer] usando el teclado ruso
/// para que coincida con lo pedido en [prompt].
class PracticeChallenge {
  final String prompt;
  final String answer;

  PracticeChallenge({required this.prompt, required this.answer});
}

// Solo letras cirílicas simples, espacio y apóstrofe: lo que el teclado en
// pantalla puede escribir. Frases con acentos marcados (á, é...) o signos
// como "?" quedan fuera de la práctica de escritura (sí se usan en el quiz
// de Inicio, que no exige escribir).
final _escribible = RegExp(r"^[а-яё\s']+$", caseSensitive: false);

PracticeChallenge generatePracticeChallenge(RusoData data, {Random? random}) {
  final rnd = random ?? Random();

  final vocabPool = [
    ...data.vocabulario,
    ...data.saludosYCortesia,
  ].where((v) => _escribible.hasMatch(v.ruso)).toList();

  final puedeVocab = vocabPool.isNotEmpty;
  final puedeSilabas = data.silabasPracticadas.isNotEmpty;

  if (!puedeVocab && !puedeSilabas) {
    return PracticeChallenge(prompt: 'Agrega vocabulario para practicar', answer: '');
  }

  final usarVocab = puedeVocab && (!puedeSilabas || rnd.nextBool());

  if (usarVocab) {
    final v = vocabPool[rnd.nextInt(vocabPool.length)];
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
