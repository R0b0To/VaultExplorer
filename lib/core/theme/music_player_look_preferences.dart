import 'package:flutter/foundation.dart';

/// The "Waveform timeline" setting (`AppSettings.useWaveformTimeline`), kept
/// where every music player can listen to it, the same way as
/// `appPredictiveBackNotifier`: the viewer's player and the library's Now
/// Playing panel are not all inside the widget tree the settings screen is.
///
/// Settings, the bootstrap and a settings import write it; players only read
/// it. When it is false they show the ordinary seek slider, as they already
/// do for a file whose waveform cannot be drawn.
final ValueNotifier<bool> appWaveformTimelineNotifier = ValueNotifier(true);

/// The "Ambient background" setting (`AppSettings.useAmbientBackground`): the
/// light picked from the cover behind the music players (the viewer's, the Now
/// Playing panel and the mini player). When it is false they have the plain
/// background they have for a track with no cover. See
/// [appWaveformTimelineNotifier] for why this is a global notifier.
final ValueNotifier<bool> appAmbientBackgroundNotifier = ValueNotifier(true);
