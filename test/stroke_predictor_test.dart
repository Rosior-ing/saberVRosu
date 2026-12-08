import 'package:flutter_test/flutter_test.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/ink/predicted_stroke.dart';
import 'package:saber/ink/stroke_predictor.dart';
import 'package:sbn/has_size.dart';
import 'package:sbn/tool_id.dart';

void main() {
  group('StrokePredictor', () {
    late StrokePredictor predictor;
    setUp(() {
      predictor = StrokePredictor(horizon: const Duration(milliseconds: 20));
    });

    void feed(List<Offset> positions, {int stepMs = 5}) {
      for (var i = 0; i < positions.length; i++) {
        predictor.eventTime = Duration(milliseconds: i * stepMs);
        predictor.addSample(positions[i]);
      }
    }

    test('continues a straight line', () {
      // 1 unit per millisecond
      feed([for (var i = 0; i < 10; i++) Offset(i * 5, 0)]);
      expect(predictor.predict(), const Offset(65, 0));
    });

    test('needs at least two samples', () {
      feed([Offset.zero]);
      expect(predictor.predict(), isNull);
    });

    test('predicts nothing when the pen is still', () {
      feed(List.filled(10, const Offset(10, 10)));
      expect(predictor.predict(), isNull);
    });

    test('predicts nothing when the pen reverses', () {
      feed(const [Offset.zero, Offset(10, 0), Offset(20, 0), Offset(10, 0)]);
      expect(predictor.predict(), isNull);
    });

    test('limits the prediction length', () {
      feed([for (var i = 0; i < 10; i++) Offset(i * 100, 0)]);
      expect(
        predictor.predict(),
        const Offset(900 + StrokePredictor.maxDistance, 0),
      );
    });

    test('forgets old samples', () {
      // Moves right, then (much later) down
      feed([
        for (var i = 0; i < 10; i++) Offset(i * 5, 0),
        for (var i = 1; i < 10; i++) Offset(45, i * 5),
      ]);
      final predicted = predictor.predict()!;
      expect(predicted.dx, 45);
      expect(predicted.dy, 65);
    });

    test('reset clears the samples', () {
      feed(const [Offset.zero, Offset(10, 0)]);
      predictor.reset();
      expect(predictor.predict(), isNull);
    });

    test('is disabled with a zero horizon', () {
      predictor = StrokePredictor(horizon: Duration.zero);
      feed(const [Offset.zero, Offset(10, 0)]);
      expect(predictor.predict(), isNull);
    });
  });

  group('withPrediction', () {
    Stroke newStroke(ToolId toolId) => Stroke(
      color: Stroke.defaultColor,
      pressureEnabled: true,
      options: StrokeOptions(size: 5, isComplete: false),
      pageIndex: 0,
      page: const HasSize(EditorPage.defaultSize),
      toolId: toolId,
    );

    StrokePredictor movingRight(Stroke stroke) {
      final predictor = StrokePredictor(
        horizon: const Duration(milliseconds: 20),
      );
      for (var i = 0; i < 10; i++) {
        final position = Offset(i * 5, 0);
        stroke.addPoint(position, 0.5);
        predictor.eventTime = Duration(milliseconds: i * 5);
        predictor.addSample(position);
      }
      return predictor;
    }

    test('extends the drawn line without changing the real stroke', () {
      final stroke = newStroke(ToolId.fountainPen);
      final predictor = movingRight(stroke);

      final drawn = withPrediction(stroke, predictor);
      expect(stroke.length, 10);
      expect(
        drawn.highQualityPath.getBounds().right,
        greaterThan(stroke.highQualityPath.getBounds().right + 15),
      );
    });

    test('leaves the shape pen alone', () {
      final stroke = newStroke(ToolId.shapePen);
      final predictor = movingRight(stroke);
      expect(withPrediction(stroke, predictor), same(stroke));
    });
  });
}
