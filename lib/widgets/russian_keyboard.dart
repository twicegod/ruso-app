import 'package:flutter/material.dart';

/// Teclado ruso en pantalla con el layout estándar ЙЦУКЕН.
class RussianKeyboard extends StatefulWidget {
  const RussianKeyboard({
    super.key,
    required this.onKeyTap,
    required this.onBackspace,
    required this.onSpace,
  });

  final ValueChanged<String> onKeyTap;
  final VoidCallback onBackspace;
  final VoidCallback onSpace;

  @override
  State<RussianKeyboard> createState() => _RussianKeyboardState();
}

class _RussianKeyboardState extends State<RussianKeyboard> {
  bool _shift = false;

  static const _row1 = ['ё', 'й', 'ц', 'у', 'к', 'е', 'н', 'г', 'ш', 'щ', 'з', 'х', 'ъ'];
  static const _row2 = ['ф', 'ы', 'в', 'а', 'п', 'р', 'о', 'л', 'д', 'ж', 'э'];
  static const _row3 = ['я', 'ч', 'с', 'м', 'и', 'т', 'ь', 'б', 'ю', '.'];

  static const _keyColor = Color(0xFF1A1A2E);
  static const _accentColor = Color(0xFF00BCD4);

  String _display(String letter) => _shift ? letter.toUpperCase() : letter;

  Widget _letterKey(String letter) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _keyColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            widget.onKeyTap(_display(letter));
            if (_shift) setState(() => _shift = false);
          },
          child: Text(_display(letter), style: const TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  Widget _wideKey({
    required Widget child,
    required VoidCallback onPressed,
    Color? backgroundColor,
  }) {
    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? _keyColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: onPressed,
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [for (final l in _row1) _letterKey(l)]),
        Row(children: [for (final l in _row2) _letterKey(l)]),
        Row(
          children: [
            _wideKey(
              backgroundColor: _shift ? _accentColor : _keyColor,
              onPressed: () => setState(() => _shift = !_shift),
              child: const Icon(Icons.arrow_upward, size: 18),
            ),
            for (final l in _row3) _letterKey(l),
            _wideKey(
              onPressed: widget.onBackspace,
              child: const Icon(Icons.backspace_outlined, size: 18),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _keyColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: widget.onSpace,
                  child: const Text('espacio'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
