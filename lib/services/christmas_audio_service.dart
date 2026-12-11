import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Service centralisé pour la musique instrumentale de Noël Aura Beauty.
///
/// Configure explicitement le contexte audio Android (`music` / `media`)
/// pour garantir un volume clair sur haut-parleur mobile, avec :
/// - lecture en boucle douce (pas de lectures simultanées),
/// - activation / coupure instantanée depuis l'icône son en haut de l'écran,
/// - mise en pause automatique lorsque l'application passe en arrière-plan,
/// - tolérance aux erreurs si la plateforme ne supporte pas l'audio.
class ChristmasAudioService {
  static const String defaultAssetPath = 'audio/christmas_music.wav';

  AudioPlayer? _player;
  bool _isPlaying = false;
  bool _isDisposed = false;

  bool get isPlaying => _isPlaying;

  AudioPlayer _ensurePlayer() {
    _player ??= AudioPlayer();
    return _player!;
  }

  /// Lance la musique de Noël (en boucle par défaut pour accompagner toute la visite).
  Future<void> play({double volume = 1.0, bool loop = true}) async {
    if (_isDisposed || _isPlaying) return;

    try {
      final player = _ensurePlayer();
      await player.setPlayerMode(PlayerMode.mediaPlayer);
      await player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
        ),
      );
      await player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.play(AssetSource(defaultAssetPath));
      _isPlaying = true;
    } catch (_) {
      // L'application reste totalement utilisable sans support audio.
      _isPlaying = false;
    }
  }

  /// Ajuste doucement le volume en cours de lecture.
  Future<void> setVolume(double volume) async {
    if (_isDisposed || _player == null) return;
    try {
      await _player!.setVolume(volume.clamp(0.0, 1.0));
    } catch (_) {}
  }

  /// Suspend la musique (ex: application mise en arrière-plan).
  Future<void> pause() async {
    if (_isDisposed || !_isPlaying) return;
    try {
      await _player?.pause();
    } catch (_) {}
  }

  /// Reprend la musique lors du retour au premier plan.
  Future<void> resume() async {
    if (_isDisposed || !_isPlaying) return;
    try {
      await _player?.resume();
    } catch (_) {}
  }

  /// Arrête la musique (ex: bouton Muet ou sortie de la saison de Noël).
  Future<void> stop() async {
    _isPlaying = false;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  /// Libère définitivement les ressources audio.
  Future<void> dispose() async {
    _isDisposed = true;
    _isPlaying = false;
    try {
      await _player?.stop();
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
