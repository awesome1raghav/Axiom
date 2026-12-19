import 'dart:ui' show Offset, Rect, Size;

import 'gs1.dart';
import 'guidance.dart';

/// One code found in one camera frame.
class Detection {
  const Detection({
    required this.rawValue,
    required this.format,
    this.bounds,
  });

  final String rawValue;
  final CodeFormat format;

  /// Normalised to the detector's frame (0..1 on both axes), already in
  /// display orientation. Null when the detector gave no position.
  final Rect? bounds;
}

/// A physical code followed across frames.
class Track {
  Track._(this.id, this.mark, this.lastSeen);

  /// Unique per physical code, not per payload: two packets with the same
  /// product number are two tracks.
  final int id;
  GuidanceMark mark;
  DateTime lastSeen;

  /// Consecutive frames that arrived without this code in them.
  int missed = 0;

  Rect? get bounds => mark.bounds;
}

/// Follows codes from frame to frame.
///
/// Each detection is matched to the nearest existing track with the same
/// payload, within [matchDistance]. Matching is one-to-one per frame, so two
/// identical codes side by side stay two labels and are never merged.
/// Tracks disappear when their code is missing from [missLimit] frames in a
/// row, or when nothing has been seen for [hold].
class GuidanceTracker {
  GuidanceTracker({
    this.hold = const Duration(milliseconds: 700),
    this.matchDistance = 0.25,
    this.missLimit = 2,
    GuidanceMark Function(Detection detection, DateTime now)? read,
  }) : _read = read ?? _defaultRead;

  final Duration hold;

  /// Largest centre-to-centre jump, as a fraction of the frame, still
  /// treated as the same code moving rather than a different one.
  final double matchDistance;

  final int missLimit;
  final GuidanceMark Function(Detection, DateTime) _read;

  final List<Track> _tracks = [];
  int _nextId = 1;

  List<Track> get tracks => List.unmodifiable(_tracks);

  static GuidanceMark _defaultRead(Detection detection, DateTime now) =>
      readMark(
        rawValue: detection.rawValue,
        format: detection.format,
        bounds: detection.bounds,
        now: now,
      );

  /// Applies one frame's detections and returns the live tracks.
  List<Track> update(List<Detection> detections, DateTime now) {
    final matched = <Track>{};

    // Detections with a position first, nearest pair first, so a code that
    // moved a little never steals the track of its identical neighbour.
    final pairs = <({Detection d, Track t, double dist})>[];
    final placed = detections.where((d) => d.bounds != null).toList();
    for (final detection in placed) {
      for (final track in _tracks) {
        if (track.mark.rawValue != detection.rawValue) continue;
        final from = track.bounds;
        if (from == null) continue;
        final dist = (from.center - detection.bounds!.center).distance;
        if (dist <= matchDistance) {
          pairs.add((d: detection, t: track, dist: dist));
        }
      }
    }
    pairs.sort((a, b) => a.dist.compareTo(b.dist));

    final used = <Detection>{};
    for (final pair in pairs) {
      if (used.contains(pair.d) || matched.contains(pair.t)) continue;
      used.add(pair.d);
      matched.add(pair.t);
      _refresh(pair.t, pair.d, now);
    }

    for (final detection in detections) {
      if (used.contains(detection)) continue;
      // A code with no position can only be matched by payload, and only to
      // a track that has no position either.
      if (detection.bounds == null) {
        final existing = _tracks
            .where(
              (t) =>
                  t.bounds == null &&
                  !matched.contains(t) &&
                  t.mark.rawValue == detection.rawValue,
            )
            .firstOrNull;
        if (existing != null) {
          matched.add(existing);
          _refresh(existing, detection, now);
          continue;
        }
      }
      final track = Track._(_nextId++, _read(detection, now), now);
      _tracks.add(track);
      matched.add(track);
    }

    for (final track in _tracks) {
      if (!matched.contains(track)) track.missed++;
    }
    return prune(now);
  }

  /// Drops tracks whose code is gone. Call on a timer too: some detectors
  /// send nothing at all when no code is in view.
  List<Track> prune(DateTime now) {
    _tracks.removeWhere(
      (t) => t.missed >= missLimit || now.difference(t.lastSeen) > hold,
    );
    return tracks;
  }

  void clear() => _tracks.clear();

  void _refresh(Track track, Detection detection, DateTime now) {
    // Re-read the payload rather than reuse the old label, so a date that
    // ticks over midnight is not stale; the position is the new one.
    track
      ..mark = _read(detection, now)
      ..lastSeen = now
      ..missed = 0;
  }
}

/// Maps a rect normalised to the detector's frame onto the preview, using
/// the same BoxFit.cover crop the preview uses. [mirrored] flips it for a
/// preview that is drawn mirrored while the detector's frame is not.
/// Returns null when the code lies wholly outside the visible crop.
Rect? projectToView(
  Rect normalised,
  Size image,
  Size view, {
  bool mirrored = false,
}) {
  if (image.width <= 0 || image.height <= 0) return null;
  if (view.width <= 0 || view.height <= 0) return null;

  final source = mirrored
      ? Rect.fromLTRB(
          1 - normalised.right,
          normalised.top,
          1 - normalised.left,
          normalised.bottom,
        )
      : normalised;

  final sx = view.width / image.width;
  final sy = view.height / image.height;
  final scale = sx > sy ? sx : sy;
  final dx = (view.width - image.width * scale) / 2;
  final dy = (view.height - image.height * scale) / 2;

  final rect = Rect.fromLTRB(
    source.left * image.width * scale + dx,
    source.top * image.height * scale + dy,
    source.right * image.width * scale + dx,
    source.bottom * image.height * scale + dy,
  );
  if (rect.right <= 0 ||
      rect.bottom <= 0 ||
      rect.left >= view.width ||
      rect.top >= view.height) {
    return null;
  }
  return rect;
}

/// Where a label of [label] size goes for a code at [target]: centred on the
/// code horizontally, above it when there is room and below otherwise, and
/// always clamped inside [view] with [margin] to spare.
Offset placeLabel({
  required Rect target,
  required Size label,
  required Size view,
  double margin = 8,
  double gap = 8,
}) {
  final maxX = view.width - label.width - margin;
  final maxY = view.height - label.height - margin;

  var x = target.center.dx - label.width / 2;
  x = maxX < margin ? margin : x.clamp(margin, maxX);

  final aboveY = target.top - gap - label.height;
  final belowY = target.bottom + gap;
  var y = aboveY >= margin ? aboveY : belowY;
  y = maxY < margin ? margin : y.clamp(margin, maxY);

  return Offset(x, y);
}
