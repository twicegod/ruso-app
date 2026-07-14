import 'package:flutter/material.dart';

import '../widgets/russian_keyboard.dart';

class TecladoScreen extends StatefulWidget {
  const TecladoScreen({super.key});

  @override
  State<TecladoScreen> createState() => _TecladoScreenState();
}

class _TecladoScreenState extends State<TecladoScreen> {
  final _controller = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teclado ruso')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                readOnly: true,
                showCursor: true,
                maxLines: 4,
                minLines: 2,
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
