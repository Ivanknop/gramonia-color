import 'dart:io';

import 'package:colores_de_gramonia/datos/textos.dart';
import 'package:flutter_test/flutter_test.dart';

/// El texto visible de una página: sin etiquetas, entidades básicas resueltas y espacios juntos.
String textoDe(String html) => html
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&amp;', '&')
    .replaceAll('&nbsp;', ' ')
    .replaceAll(RegExp(r'\s+'), ' ');

String junto(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

void main() {
  final es = File('pagina/privacidad/index.html').readAsStringSync();
  final en = File('pagina/privacidad/en/index.html').readAsStringSync();

  test('la web y la app muestran la misma fecha de actualización', () {
    for (final pagina in [es, en]) {
      expect(pagina, contains('datetime="${Textos.privacidadFechaIso}"'));
    }
    expect(textoDe(es), contains(Textos.privacidadActualizada));
  });

  test('la página en español dice lo mismo que la app', () {
    final texto = textoDe(es);
    expect(texto, contains(junto(Textos.privacidadIntro)));
    for (final (titulo, parrafos) in Textos.privacidadSecciones) {
      expect(texto, contains(titulo));
      for (final p in parrafos) {
        expect(texto, contains(junto(p)));
      }
    }
  });

  test('las dos páginas tienen el mismo contacto y se enlazan entre sí', () {
    for (final pagina in [es, en]) {
      expect(pagina, contains('mailto:${Textos.privacidadEmail}'));
    }
    expect(es, contains('href="en/"'));
    expect(en, contains('href="../"'));
    expect(Textos.privacidadUrl, endsWith('/privacidad/'));
  });

  test('la web no carga nada de afuera', () {
    for (final archivo in Directory('pagina').listSync(recursive: true).whereType<File>()) {
      if (!RegExp(r'\.(html|css)$').hasMatch(archivo.path)) continue;
      final externos = RegExp(r'''(src|href)=["']https?:|url\(["']?https?:|@import''')
          .allMatches(archivo.readAsStringSync());
      expect(externos, isEmpty, reason: archivo.path);
    }
  });
}
