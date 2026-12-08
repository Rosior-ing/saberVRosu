import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/ink/stroke_predictor.dart';
import 'package:sbn/tool_id.dart';

/// Returns a copy of the stroke in progress, extended to the predicted
/// pen position, or [stroke] itself if there's nothing to predict.
Stroke withPrediction(Stroke stroke, [StrokePredictor? predictor]) {
  // The shape pen replaces the stroke with a shape, so leave it alone
  if (stroke.toolId == ToolId.shapePen || stroke.isEmpty) return stroke;

  final predicted = (predictor ?? StrokePredictor.instance).predict();
  if (predicted == null) return stroke;

  final copy = stroke.copy();
  // perfect_freehand's streamline only moves part of the way towards each
  // point, so repeat the predicted point for the line to actually reach it
  for (var i = 0; i < 3; i++) {
    copy.addPoint(predicted, stroke.lastPressure);
  }
  return copy;
}
