import 'package:flutter/material.dart';

import '../models/ruso_data.dart';
import '../services/quiz_generator.dart';

class InicioTab extends StatefulWidget {
  const InicioTab({super.key, required this.data});
  final RusoData data;

  @override
  State<InicioTab> createState() => _InicioTabState();
}

// 0 = solo la pregunta, 1 = respuesta revelada, 2 = detalle + listo para seguir
enum _Etapa { pregunta, respuesta, detalle }

class _InicioTabState extends State<InicioTab> {
  late QuizCard _card;
  _Etapa _etapa = _Etapa.pregunta;
  int _aciertos = 0;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _card = generateQuizCard(widget.data);
  }

  void _mostrarRespuesta() => setState(() => _etapa = _Etapa.respuesta);

  void _responder(bool sabia) {
    setState(() {
      _total++;
      if (sabia) _aciertos++;
      _etapa = _Etapa.detalle;
    });
  }

  void _siguiente() {
    setState(() {
      _card = generateQuizCard(widget.data);
      _etapa = _Etapa.pregunta;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.data.curso.isEmpty ? 'Ruso' : widget.data.curso),
            if (widget.data.nivelActual.isNotEmpty)
              Text(
                widget.data.nivelActual,
                style: const TextStyle(fontSize: 12, color: Colors.white54),
              ),
          ],
        ),
        actions: [
          if (_total > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('Aciertos: $_aciertos/$_total')),
            ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _card.pregunta,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, height: 1.4),
                      ),
                      if (_etapa != _Etapa.pregunta) ...[
                        const Divider(height: 28),
                        Text(
                          _card.respuestaCorta,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                      if (_etapa == _Etapa.detalle && _card.detalle != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _card.detalle!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions() {
    switch (_etapa) {
      case _Etapa.pregunta:
        return ElevatedButton.icon(
          onPressed: _mostrarRespuesta,
          icon: const Icon(Icons.visibility),
          label: const Text('Mostrar respuesta'),
        );
      case _Etapa.respuesta:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: () => _responder(false),
              icon: const Icon(Icons.close),
              label: const Text('No lo sabía'),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () => _responder(true),
              icon: const Icon(Icons.check),
              label: const Text('Lo sabía'),
            ),
          ],
        );
      case _Etapa.detalle:
        return ElevatedButton.icon(
          onPressed: _siguiente,
          icon: const Icon(Icons.refresh),
          label: const Text('Siguiente'),
        );
    }
  }
}
