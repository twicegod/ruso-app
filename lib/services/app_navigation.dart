import 'package:flutter/foundation.dart';

/// Índice de la pestaña activa en HomeScreen. Compartido para que tocar la
/// notificación pueda saltar directo a Ajustes, desde primer plano, segundo
/// plano o con la app cerrada.
final ValueNotifier<int> selectedTabNotifier = ValueNotifier<int>(0);

const int ajustesTabIndex = 4;
