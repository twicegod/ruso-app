import 'package:flutter/material.dart';

import '../models/ruso_data.dart';
import '../services/practice_generator.dart';
import '../widgets/russian_keyboard.dart';

class TecladoScreen extends StatefulWidget {
  const TecladoScreen({super.key, required this.data});
  final RusoData data;

  @override
  State<TecladoScreen> createState() => _TecladoScreenState();
}

class _TecladoScreenState extends State<TecladoScreen> {
  final _controller = TextEditingController();
  late PracticeChallenge _challenge;
  String? _feedback;
  bool _correcto = false;

  @override
  void initState() {
    super.initState();
    _challenge = generatePracticeChallenge(widget.data);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insert(String character) {
    final text = _controller.text;
    final selection = _controller.selection;
    final start = selection.start < 0 ? text.length : selection.start;
    final end = selection.end < 0 ? text.length : selection.end;
    final newText = text.replaceRange(start, end, character);
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + character.length),
    );
  }

  void _backspace() {
    final text = _controller.text;
    final selection = _controller.selection;
    var start = selection.start < 0 ? text.length : selection.start;
    var end = selection.end < 0 ? text.length : selection.end;
    if (start == end) {
      if (start == 0) return;
      start -= 1;
    }
    final newText = text.replaceRange(start, end, '');
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start),
    );
  }

  void _comprobar() {
    final respuesta = _controller.text.trim().toLowerCase();
    final correcto = respuesta.isNotEmpty && respuesta == _challenge.answer;
    setState(() {
      _correcto = correcto;
      _feedback = correcto
          ? '¡Correcto! 🎉'
          : "Casi... la respuesta era: ${_challenge.answer}";
    });
  }

  void _nuevoReto() {
    setState(() {
      _challenge = generatePracticeChallenge(widget.data);
      _feedback = null;
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teclado ruso')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _challenge.prompt,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      if (_feedback != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _feedback!,
                          style: TextStyle(
                            color: _correcto ? Colors.lightGreenAccent : Colors.orangeAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: _comprobar,
                              child: const Text('Comprobar'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: _nuevoReto,
                            child: const Text('Nueva palabra'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _controller,
                readOnly: true,
                showCursor: true,
                maxLines: 3,
                minLines: 1,
                style: const TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  hintText: 'Практика — practica aquí',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => setState(() => _controller.clear()),
                  icon: const Icon(Icons.clear),
                  label: const Text('Borrar todo'),
                ),
              ),
              const Spacer(),
              RussianKeyboard(
                onKeyTap: _insert,
                onBackspace: _backspace,
                onSpace: () => _insert(' '),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
