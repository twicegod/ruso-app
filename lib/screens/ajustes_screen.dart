import 'package:flutter/material.dart';

import '../models/ruso_data.dart';
import '../services/background_tasks.dart';
import '../services/github_sync_service.dart';
import '../services/notification_service.dart';
import '../services/random_review.dart';
import '../services/ruso_repository.dart';
import '../services/settings_service.dart';

String _formatNivelKey(String key) {
  final parts = key.split('_');
  if (parts.length >= 3 && parts[0] == 'nivel') {
    final resto = parts.sublist(2).join(' ');
    final restoCap = resto.isEmpty ? resto : resto[0].toUpperCase() + resto.substring(1);
    return 'Nivel ${parts[1]}: $restoCap';
  }
  final spaced = key.replaceAll('_', ' ');
  return spaced.isEmpty ? spaced : spaced[0].toUpperCase() + spaced.substring(1);
}

Widget _rutaIcon(String value) {
  final v = value.toUpperCase();
  if (v.contains('AQUI ESTAMOS')) {
    return const Icon(Icons.play_circle_fill, color: Color(0xFFE0AF68));
  }
  if (v.contains('HECHO')) {
    return const Icon(Icons.check_circle, color: Color(0xFF7DCFB6));
  }
  return const Icon(Icons.radio_button_unchecked, color: Colors.white38);
}

class AjustesScreen extends StatefulWidget {
  const AjustesScreen({super.key, required this.data});
  final RusoData data;

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final _urlController = TextEditingController();
  bool _loaded = false;
  bool _loadingSync = false;
  bool _notificationsEnabled = false;
  int _intervalMinutes = SettingsService.defaultIntervalMinutes;

  static const _intervalOptions = <int, String>{
    30: '30 minutos',
    60: '1 hora',
    120: '2 horas',
    180: '3 horas',
    240: '4 horas',
    360: '6 horas',
    480: '8 horas',
    720: '12 horas',
    1440: '24 horas',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final url = await SettingsService.instance.getGithubUrl();
    final enabled = await SettingsService.instance.getNotificationsEnabled();
    final interval = await SettingsService.instance.getIntervalMinutes();
    if (!mounted) return;
    setState(() {
      _urlController.text = url ?? '';
      _notificationsEnabled = enabled;
      _intervalMinutes = interval;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _syncFromGithub() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _snack('Pega primero la URL raw de GitHub.');
      return;
    }
    setState(() => _loadingSync = true);
    try {
      await SettingsService.instance.setGithubUrl(url);
      final data = await GithubSyncService().syncFromUrl(url);
      _snack('Actualizado: ${data.vocabulario.length} palabras, ${data.alfabeto.length} letras.');
    } catch (e) {
      _snack('Error al actualizar: $e');
    } finally {
      if (mounted) setState(() => _loadingSync = false);
    }
  }

  Future<void> _importManual() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Importar JSON manual'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            maxLines: 10,
            decoration: const InputDecoration(hintText: 'Pega aquí el contenido del .json'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Importar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.trim().isEmpty) return;
    try {
      final data = await RusoRepository.instance.saveJsonString(text);
      _snack('Importado: ${data.vocabulario.length} palabras, ${data.alfabeto.length} letras.');
    } catch (e) {
      _snack('JSON inválido: $e');
    }
  }

  Future<void> _onToggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    await SettingsService.instance.setNotificationsEnabled(value);
    if (value) {
      await NotificationService.instance.init();
      await NotificationService.instance.requestPermission();
      await schedulePeriodicReview(Duration(minutes: _intervalMinutes));
      _snack('Notificaciones activadas cada ${_intervalOptions[_intervalMinutes]}.');
    } else {
      await cancelPeriodicReview();
      _snack('Notificaciones desactivadas.');
    }
  }

  Future<void> _onIntervalChanged(int? minutes) async {
    if (minutes == null) return;
    setState(() => _intervalMinutes = minutes);
    await SettingsService.instance.setIntervalMinutes(minutes);
    if (_notificationsEnabled) {
      await schedulePeriodicReview(Duration(minutes: minutes));
      _snack('Intervalo actualizado a ${_intervalOptions[minutes]}.');
    }
  }

  Future<void> _testNotificationNow() async {
    final data = RusoRepository.instance.dataNotifier.value;
    if (data == null) return;
    await NotificationService.instance.init();
    await NotificationService.instance.requestPermission();
    await NotificationService.instance.showReview(pickRandomReviewMessage(data));
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.data.rutaAprendizaje.isNotEmpty) ...[
            Text('Progreso del curso', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: widget.data.rutaAprendizaje.entries
                    .map(
                      (e) => ListTile(
                        leading: _rutaIcon(e.value),
                        title: Text(_formatNivelKey(e.key)),
                        subtitle: Text(e.value),
                      ),
                    )
                    .toList(),
              ),
            ),
            const Divider(height: 32),
          ],
          Text('Actualizar vocabulario', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            decoration: InputDecoration(
              labelText: 'Raw URL de GitHub',
              hintText: 'https://raw.githubusercontent.com/usuario/repo/main/ruso_progreso.json',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _loadingSync ? null : _syncFromGithub,
                  icon: _loadingSync
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_download),
                  label: const Text('Actualizar ahora'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _importManual,
                icon: const Icon(Icons.paste),
                label: const Text('Importar manual'),
              ),
            ],
          ),
          const Divider(height: 32),
          Text('Recordatorios', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Notificaciones activadas'),
            value: _notificationsEnabled,
            onChanged: _onToggleNotifications,
          ),
          DropdownButtonFormField<int>(
            initialValue: _intervalMinutes,
            decoration: InputDecoration(
              labelText: 'Repetir cada',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            items: [
              for (final entry in _intervalOptions.entries)
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: _onIntervalChanged,
          ),
          const SizedBox(height: 4),
          const Text(
            'El horario es aproximado: Android puede retrasar tareas en segundo plano para ahorrar batería.',
            style: TextStyle(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _testNotificationNow,
            icon: const Icon(Icons.notifications_active),
            label: const Text('Probar notificación ahora'),
          ),
        ],
      ),
    );
  }
}
