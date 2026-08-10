import 'package:flutter/material.dart';

import '../models/ruso_data.dart';

class _Entry {
  final VocabularioItem item;
  final String categoria;
  final IconData icono;

  _Entry(this.item, this.categoria, this.icono);
}

class VocabularioTab extends StatefulWidget {
  const VocabularioTab({super.key, required this.data});
  final RusoData data;

  @override
  State<VocabularioTab> createState() => _VocabularioTabState();
}

class _VocabularioTabState extends State<VocabularioTab> {
  String _query = '';
  final Set<String> _revelados = {};

  @override
  Widget build(BuildContext context) {
    final todas = [
      ...widget.data.vocabulario.map((v) => _Entry(v, 'palabra', Icons.menu_book_outlined)),
      ...widget.data.saludosYCortesia.map((v) => _Entry(v, 'saludo', Icons.waving_hand_outlined)),
      ...widget.data.frasesEncadenadas.map((v) => _Entry(v, 'frase', Icons.short_text)),
    ];

    final query = _query.toLowerCase();
    final items = todas.where((e) {
      if (query.isEmpty) return true;
      final v = e.item;
      return v.ruso.toLowerCase().contains(query) ||
          v.significado.toLowerCase().contains(query) ||
          v.sonido.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Vocabulario')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar palabra, saludo o frase...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Sin resultados'))
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final entry = items[i];
                      final v = entry.item;
                      final clave = '${entry.categoria}:${v.ruso}';
                      final revelado = _revelados.contains(clave);
                      return ListTile(
                        leading: Icon(entry.icono, color: Colors.white54),
                        title: Text('${v.ruso} (${v.sonido})'),
                        subtitle: Text(revelado ? v.significado : '••••••'),
                        trailing: IconButton(
                          icon: Icon(revelado ? Icons.visibility : Icons.visibility_off),
                          tooltip: revelado ? 'Ocultar significado' : 'Ver significado',
                          onPressed: () => setState(() {
                            if (revelado) {
                              _revelados.remove(clave);
                            } else {
                              _revelados.add(clave);
                            }
                          }),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
