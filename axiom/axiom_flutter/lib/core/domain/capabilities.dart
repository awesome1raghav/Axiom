import 'package:flutter/foundation.dart';

/// Whether a capability is actually wired up.
///
/// The interface reads this instead of assuming. Every one of these starts
/// at [notBuilt] and only moves when a real implementation is connected, so
/// a half-finished build cannot pretend to be a finished one.
enum CapabilityState {
  /// No implementation exists in this build.
  notBuilt('Not available in this build'),

  /// Implemented, but the person has not granted what it needs.
  needsPermission('Needs permission'),

  /// Implemented, but something it depends on is missing or offline.
  unavailable('Unavailable right now'),

  /// A fixture stands in for it, and the interface says so.
  sample('Sample data'),

  ready('Available');

  const CapabilityState(this.label);

  final String label;

  bool get isUsable => this == CapabilityState.ready;
}

/// What this build can and cannot do, in one place.
@immutable
class AppCapabilities {
  const AppCapabilities({
    this.referenceCatalogue = CapabilityState.notBuilt,
    this.sessionStorage = CapabilityState.notBuilt,
    this.camera = CapabilityState.notBuilt,
    this.recognition = CapabilityState.notBuilt,
    this.spatialModel = CapabilityState.notBuilt,
    this.answers = CapabilityState.notBuilt,
    this.voice = CapabilityState.notBuilt,
    this.measurement = CapabilityState.notBuilt,
    this.cloudSync = CapabilityState.notBuilt,
    this.collaboration = CapabilityState.notBuilt,
  });

  /// The library of known objects.
  final CapabilityState referenceCatalogue;

  /// Where a session is kept between uses.
  final CapabilityState sessionStorage;

  final CapabilityState camera;
  final CapabilityState recognition;
  final CapabilityState spatialModel;
  final CapabilityState answers;
  final CapabilityState voice;
  final CapabilityState measurement;
  final CapabilityState cloudSync;
  final CapabilityState collaboration;
}

/// Preferences that change how the app behaves, not how it looks.
@immutable
class AxiomSettings {
  const AxiomSettings({
    this.reduceMotion = false,
    this.highContrast = false,
    this.keepCapturesOnDevice = true,
    this.showEvidenceBadges = true,
    this.textScaleBoost = 0,
  });

  /// Set by the person, on top of whatever the operating system asks for.
  final bool reduceMotion;
  final bool highContrast;

  /// Captures never leave the device. Turning this off does nothing yet.
  final bool keepCapturesOnDevice;

  final bool showEvidenceBadges;
  final int textScaleBoost;

  AxiomSettings copyWith({
    bool? reduceMotion,
    bool? highContrast,
    bool? keepCapturesOnDevice,
    bool? showEvidenceBadges,
    int? textScaleBoost,
  }) {
    return AxiomSettings(
      reduceMotion: reduceMotion ?? this.reduceMotion,
      highContrast: highContrast ?? this.highContrast,
      keepCapturesOnDevice: keepCapturesOnDevice ?? this.keepCapturesOnDevice,
      showEvidenceBadges: showEvidenceBadges ?? this.showEvidenceBadges,
      textScaleBoost: textScaleBoost ?? this.textScaleBoost,
    );
  }
}
