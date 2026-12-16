import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thumbnail_youtube/utils/extensions.dart';
import 'package:thumbnail_youtube/utils/utilities.dart';

void main() {
  group('convertUrlToId', () {
    const String id = 'dQw4w9WgXcQ';

    test('returns null for an empty string', () {
      expect(convertUrlToId(''), isNull);
    });

    test('returns a bare 11-character id as is', () {
      expect(convertUrlToId(id), id);
    });

    test('extracts the id from youtube.com watch URLs', () {
      expect(convertUrlToId('https://www.youtube.com/watch?v=$id'), id);
      expect(convertUrlToId('https://m.youtube.com/watch?v=$id'), id);
      expect(convertUrlToId('https://youtube.com/watch?v=$id&t=42s'), id);
    });

    test('extracts the id from youtu.be short URLs', () {
      expect(convertUrlToId('https://youtu.be/$id'), id);
      expect(convertUrlToId('https://youtu.be/$id?si=abc'), id);
    });

    test('trims surrounding whitespace', () {
      expect(convertUrlToId('  https://youtu.be/$id  '), id);
    });

    test('returns null for URLs that are not YouTube videos', () {
      expect(convertUrlToId('https://example.com/watch?v=$id'), isNull);
      expect(convertUrlToId('https://www.youtube.com/channel/abc'), isNull);
    });
  });

  group('ColorX', () {
    test('colorToHex formats as uppercase #RRGGBB', () {
      expect(const Color(0xFFFF8000).colorToHex(), '#FF8000');
      expect(
        const Color(0xFF0A0B0C).colorToHex(leadingHashSign: false),
        '0A0B0C',
      );
    });

    test('contrast darkens in light mode and lightens in dark mode', () {
      const Color color = Color(0xFF808080);
      expect(color.contrast(16, false).colorToHex(), '#707070');
      expect(color.contrast(16, true).colorToHex(), '#909090');
    });

    test('contrast clamps channels to 0..255', () {
      expect(
        const Color(0xFF050505).contrast(50, false).colorToHex(),
        '#000000',
      );
      expect(
        const Color(0xFFFAFAFA).contrast(50, true).colorToHex(),
        '#FFFFFF',
      );
    });

    test('transform inverts the color only when reverse is true', () {
      const Color color = Color(0xFF102030);
      expect(color.transform(false), color);
      expect(color.transform(true).colorToHex(), '#EFDFCF');
    });
  });

  group('local historic', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('adds video ids once, in order, and can be cleared', () async {
      expect(await getLocalHistoric(), isEmpty);

      await addToHistoric('aaaaaaaaaaa');
      await addToHistoric('bbbbbbbbbbb');
      await addToHistoric('aaaaaaaaaaa');
      expect(await getLocalHistoric(), <String>['aaaaaaaaaaa', 'bbbbbbbbbbb']);

      await klearLocalHistoric();
      expect(await getLocalHistoric(), isEmpty);
    });
  });

  testWidgets('withAllPadding wraps the widget in Padding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Text('thumb'),
      ).withAllPadding(12),
    );

    final Padding padding = tester.widget<Padding>(find.byType(Padding));
    expect(padding.padding, const EdgeInsets.all(12));
    expect(find.text('thumb'), findsOneWidget);
  });
}
