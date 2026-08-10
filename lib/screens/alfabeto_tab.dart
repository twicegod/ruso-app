import 'package:flutter/material.dart';

import '../data/russian_letter_names.dart';
import '../models/ruso_data.dart';

class AlfabetoTab extends StatelessWidget {
  const AlfabetoTab({super.key, required this.data});
  final RusoData data;

  void _showLetterDetail(BuildContext context, AlfabetoLetra l) {
    final nombre = letterName(l.mayus, l.sonido);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${l.mayus} ${l.minus}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Se llama: $nombre', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Suena aprox.: ${l.sonido} (${l.tipo})'),
            const SizedBox(height: 8),
            Text(l.ejemplo),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alfabeto')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.9,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: data.alfabeto.length,
            itemBuilder: (context, i) {
              final l = data.alfabeto[i];
              return Card(
                child: InkWell(
                  onTap: () => _showLetterDetail(context, l),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${l.mayus} ${l.minus}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'se dice "${letterName(l.mayus, l.sonido)}"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text('Letras tramposas', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...data.letrasTramposas.map(
            (t) => Card(
              child: ListTile(
                title: Text(t.letra),
                subtitle: Text("Parece '${t.parece}' pero es ${t.es}"),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Regla del acento', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data.reglaAcento.reglaDeOro.isNotEmpty) Text(data.reglaAcento.reglaDeOro),
                  const SizedBox(height: 8),
                  ...data.reglaAcento.cambiosPrincipales.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $c'),
                    ),
                  ),
                  if (data.reglaAcento.notaImportante.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      data.reglaAcento.notaImportante,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                  if (data.reglaAcento.notaEscritura.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      data.reglaAcento.notaEscritura,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (data.reglasExtra.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Otras reglas', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...data.reglasExtra.map(
              (regla) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(regla.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (regla.descripcion.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(regla.descripcion),
                      ],
                      ...regla.ejemplos.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('• $e'),
                        ),
                      ),
                      if (regla.nota.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(regla.nota, style: const TextStyle(fontStyle: FontStyle.italic)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
