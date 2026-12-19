import 'package:flutter/foundation.dart';

enum ViewMode {
  /// The camera feed with overlays anchored to it.
  live('Live'),

  /// Questions and answers about this object, as a conversation.
  chat('Chat'),

  /// The 3D reference model, detached from the camera.
  spatial('3D'),

  /// The record: captures, sources, measurements, answers.
  evidence('Evidence');

  const ViewMode(this.label);

  final String label;
}

enum AssetState {
  /// No model is bundled for this reference. Expected, not an error.
  absent('No 3D model'),
  loading('Loading model'),
  ready('Model ready'),

  /// This device or build cannot render it.
  unsupported('3D not supported here'),
  failed('Model could not load');

  const AssetState(this.label);

  final String label;

  bool get canRender => this == AssetState.ready;
}

/// What the 3D view is currently showing.
///
/// [internalsVisible] stays false until the revision is confirmed: showing
/// someone the inside of a machine that may not be theirs is the one thing
/// this view must never do casually.
@immutable
class ViewerState {
  const ViewerState({
    this.mode = ViewMode.live,
    this.assetState = AssetState.absent,
    this.selectedComponentId,
    this.isolated = false,
    this.exploded = false,
    this.internalsVisible = false,
    this.crossSection = false,
    this.loadProgress,
    this.message,
  });

  final ViewMode mode;
  final AssetState assetState;
  final String? selectedComponentId;
  final bool isolated;
  final bool exploded;
  final bool internalsVisible;
  final bool crossSection;
  final double? loadProgress;

  /// Why the view looks the way it does, when that needs saying.
  final String? message;

  ViewerState copyWith({
    ViewMode? mode,
    AssetState? assetState,
    String? selectedComponentId,
    bool clearSelection = false,
    bool? isolated,
    bool? exploded,
    bool? internalsVisible,
    bool? crossSection,
    double? loadProgress,
    String? message,
    bool clearMessage = false,
  }) {
    return ViewerState(
      mode: mode ?? this.mode,
      assetState: assetState ?? this.assetState,
      selectedComponentId: clearSelection
          ? null
          : (selectedComponentId ?? this.selectedComponentId),
      isolated: isolated ?? this.isolated,
      exploded: exploded ?? this.exploded,
      internalsVisible: internalsVisible ?? this.internalsVisible,
      crossSection: crossSection ?? this.crossSection,
      loadProgress: loadProgress ?? this.loadProgress,
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}
