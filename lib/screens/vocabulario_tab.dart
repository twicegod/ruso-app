import 'package:flutter/material.dart';

import '../models/ruso_data.dart';

class VocabularioTab extends StatefulWidget {
  const VocabularioTab({super.key, required this.data});
  final RusoData data;

  @override
  State<VocabularioTab> createState() => _VocabularioTabState();
}

class _VocabularioTabState extends State<VocabularioTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final items = widget.data.vocabulario.where((v) {
      if (query.isEmpty) return true;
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
                hintText: 'Buscar palabra o significado...',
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
                      final v = items[i];
                      return ListTile(
                        title: Text('${v.ruso}  —  ${v.significado}'),
                        subtitle: Text(v.sonido),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
