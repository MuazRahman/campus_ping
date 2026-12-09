import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _loadTranslations(String language) {
  final file = File('assets/translations/$language.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  final english = _loadTranslations('en');
  final bangla = _loadTranslations('bn');

  test('English and Bangla define identical key sets', () {
    expect(
      bangla.keys.toSet(),
      english.keys.toSet(),
      reason: 'Translation files must stay in sync',
    );
  });

  test('translation files contain no empty values', () {
    for (final entry in english.entries) {
      expect(entry.value.toString().trim(), isNotEmpty, reason: entry.key);
    }
    for (final entry in bangla.entries) {
      expect(entry.value.toString().trim(), isNotEmpty, reason: entry.key);
    }
  });

  test('every key used via .tr() exists in both languages', () {
    final keyPattern = RegExp(r"""'([a-zA-Z0-9_]+)'\.tr\(""");
    final usedKeys = <String>{};

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('.g.dart') ||
          entity.path.endsWith('.freezed.dart')) {
        continue;
      }
      final source = entity.readAsStringSync();
      for (final match in keyPattern.allMatches(source)) {
        usedKeys.add(match.group(1)!);
      }
    }

    expect(usedKeys, isNotEmpty);
    for (final key in usedKeys) {
      expect(english, contains(key), reason: 'Missing en translation: $key');
      expect(bangla, contains(key), reason: 'Missing bn translation: $key');
    }
  });

  test('no hardcoded user-facing Text literals', () {
    final literalPattern = RegExp(r"""Text\(\s*(['"])(.*?)\1""");
    final localizedPattern = RegExp(r'^\s*\.tr\(');
    final violations = <String>[];

    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.endsWith('.g.dart') ||
          entity.path.endsWith('.freezed.dart')) {
        continue;
      }
      final source = entity.readAsStringSync();
      for (final match in literalPattern.allMatches(source)) {
        final remainder = source.substring(match.end);
        if (!localizedPattern.hasMatch(remainder)) {
          violations.add('${entity.path}: ${match.group(0)}');
        }
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('the nine core keys from the brief are present', () {
    const required = <String>[
      'app_name',
      'notices',
      'mark_all_read',
      'all',
      'unread',
      'new',
      'no_notices',
      'all_caught_up',
      'load_error',
      'save_failed',
      'retry',
      'classes',
      'exams',
      'general',
    ];
    for (final key in required) {
      expect(english, contains(key), reason: 'en.json missing $key');
      expect(bangla, contains(key), reason: 'bn.json missing $key');
    }
  });
}
