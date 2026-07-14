import 'package:flutter/material.dart';

import '../models/ruso_data.dart';
import '../services/random_review.dart';

class InicioTab extends StatefulWidget {
  const InicioTab({super.key, required this.data});
  final RusoData data;

  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab> {
  late String _message;

  @override
  void initState() {
    super.initState();
    _message = pickRandomReviewMessage(widget.data);
  }

  void _next() => setState(() => _message = pickRandomReviewMessage(widget.data));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.data.curso.isEmpty ? 'Ruso' : widget.data.curso)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _next,
                icon: const Icon(Icons.refresh),
                label: const Text('Otra tarjeta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
