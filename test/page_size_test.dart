import 'package:flutter_test/flutter_test.dart';
import 'package:saber/data/editor/page.dart';

import 'utils/matches_points.dart';

void main() {
  group('EditorPage.normalizePageSize', () {
    const normalize = EditorPage.normalizePageSize;

    test('portrait A4', () {
      expect(normalize(210, 297), MatchesSize(1000, 1414.2));
    });
    test('landscape A4', () {
      expect(normalize(297, 210), MatchesSize(1414.2, 1000));
    });

    test('square', () {
      expect(normalize(100, 100), MatchesSize(1189.2, 1189.2));
    });

    test('landscape 16:9', () {
      expect(normalize(16, 9), MatchesSize(1585.6, 891.9));
    });
    test('portrait 9:16', () {
      expect(normalize(9, 16), MatchesSize(891.9, 1585.6));
    });

    test('tall portrait', () {
      expect(normalize(1, 3), MatchesSize(686.6, 2059.8));
    });
    test('very tall portrait', () {
      expect(normalize(1, 5), MatchesSize(531.8, 2659.1));
    });

    test('zero', () {
      expect(normalize(0, 1), EditorPage.defaultSize);
    });
    test('negative', () {
      expect(normalize(1, -1), EditorPage.defaultSize);
    });
    test('NaN', () {
      expect(normalize(1, double.nan), EditorPage.defaultSize);
    });
    test('Infinite', () {
      expect(normalize(1, double.infinity), EditorPage.defaultSize);
    });
  });
}
