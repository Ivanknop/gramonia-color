import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Los personajes salen del canon (`canon/assets/personajes/`) y se declaran
/// uno por uno en el pubspec, para que el APK lleve solo los que se usan.
void main() {
  final ruta = RegExp(r'canon/assets/personajes/\w+\.webp');
  final usados = {
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart'))
        ...ruta.allMatches(f.readAsStringSync()).map((m) => m[0]!),
  };
  final declarados = {
    ...ruta.allMatches(File('pubspec.yaml').readAsStringSync()).map((m) => m[0]!),
  };

  test('cada dibujo que usa el juego está en el canon y en el pubspec', () {
    expect(usados, isNotEmpty);
    for (final d in usados) {
      expect(File(d).existsSync(), isTrue, reason: d);
      expect(declarados, contains(d));
    }
  });

  test('el pubspec no suma dibujos que el juego no usa', () {
    expect(declarados.difference(usados), isEmpty);
  });
}
