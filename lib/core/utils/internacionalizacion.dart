import 'package:flutter/material.dart';

// Este archivo define como se manejara la internacionalizacion en la aplicacion
// Para usarlo, necesitas agregar las dependencias correspondientes en pubspec.yaml
// y crear los archivos de traduccion en el directorio l10n

// Archivo de configuracion para internacionalizacion
class InternacionalizacionConfig {
  // Idiomas soportados
  static const List<Locale> supportedLocales = [
    Locale('en', 'US'), // Ingles
    Locale('es', 'ES'), // Espanol
  ];

  // Delegados para las internacionalizaciones (pendiente de configuracion)
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [];
}
