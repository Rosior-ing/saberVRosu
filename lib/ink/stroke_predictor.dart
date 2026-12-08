import 'dart:math';
import 'dart:ui';

/// Guesses where the pen tip will be a few milliseconds from now,
/// to hide the delay between the pen moving and the line appearing.
///
/// The prediction is only used to draw the stroke in progress.
/// It is never added to the stroke or saved to the file.
class StrokePredictor {
  new({this.horizon = const Duration(milliseconds: _defaultHorizonMs)});

  static final instance = StrokePredictor();

  /// Override with `--dart-define=STROKE_PREDICTION_MS=0` to disable.
  static const _defaultHorizonMs = int.fromEnvironment(
    'STROKE_PREDICTION_MS',
    defaultValue: 25,
  );

  /// How far into the future to predict.
  final Duration horizon;

  /// Only samples this recent are used to estimate the velocity.
  static const _window = Duration(milliseconds: 30);

  /// The longest allowed prediction, in page units.
  static const maxDistance = 40.0;

  /// The timestamp of the latest pointer event.
  Duration? eventTime;

  final _samples = <(Offset, Duration)>[];

  void reset() => _samples.clear();

  /// Records the pen position at [eventTime].
  void addSample(Offset position) {
    final time = eventTime;
    if (time == null) return;

    _samples.add((position, time));
    // Keep one sample older than the window, so there's always a baseline
    while (_samples.length > 2 && time - _samples[1].$2 >= _window) {
      _samples.removeAt(0);
    }
  }

  /// The predicted pen position, or null if there isn't enough movement.
  Offset? predict() {
    if (horizon <= Duration.zero || _samples.length < 2) return null;

    final (first, firstTime) = _samples.first;
    final (last, lastTime) = _samples.last;
    final elapsed = (lastTime - firstTime).inMicroseconds;
    if (elapsed <= 0) return null;

    var offset = (last - first) * (horizon.inMicroseconds / elapsed);

    // Predict less when the pen is turning, to avoid overshooting corners
    if (_samples.length >= 3) {
      final middle = _samples[_samples.length ~/ 2].$1;
      final before = middle - first;
      final after = last - middle;
      final lengths = before.distance * after.distance;
      if (lengths == 0) return null;
      final cosine = (before.dx * after.dx + before.dy * after.dy) / lengths;
      offset *= max(0, cosine);
    }

    final distance = offset.distance;
    if (distance < 1 || !distance.isFinite) return null;
    if (distance > maxDistance) offset *= maxDistance / distance;

    return last + offset;
  }
}
