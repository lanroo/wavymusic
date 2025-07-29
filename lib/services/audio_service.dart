import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentTrackId;
  bool _isPlaying = false;

  // Controla o volume baseado na visibilidade do card
  void handleVisibilityChanged(String trackId, bool isVisible, String audioUrl) async {
    if (isVisible) {
      // Se o card está visível e não é a música atual, toca ela
      if (_currentTrackId != trackId) {
        await stopCurrent();
        _currentTrackId = trackId;
        await _audioPlayer.play(UrlSource(audioUrl));
        _isPlaying = true;
      }
    } else if (_currentTrackId == trackId) {
      // Se o card saiu da tela e era a música atual, para ela
      await stopCurrent();
    }
  }

  Future<void> stopCurrent() async {
    if (_isPlaying) {
      await _audioPlayer.stop();
      _currentTrackId = null;
      _isPlaying = false;
    }
  }

  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}

class TrackVisibilityDetector extends StatefulWidget {
  final String trackId;
  final String audioUrl;
  final Widget child;

  const TrackVisibilityDetector({
    super.key,
    required this.trackId,
    required this.audioUrl,
    required this.child,
  });

  @override
  State<TrackVisibilityDetector> createState() => _TrackVisibilityDetectorState();
}

class _TrackVisibilityDetectorState extends State<TrackVisibilityDetector> {
  final AudioService _audioService = AudioService();
  final GlobalKey _key = GlobalKey();
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVisibility();
    });
  }

  @override
  void dispose() {
    if (_isVisible) {
      _audioService.handleVisibilityChanged(widget.trackId, false, widget.audioUrl);
    }
    super.dispose();
  }

  void _checkVisibility() {
    if (!mounted) return;

    final RenderObject? renderObject = _key.currentContext?.findRenderObject();
    if (renderObject == null) return;

    final RenderBox box = renderObject as RenderBox;
    final Offset position = box.localToGlobal(Offset.zero);
    
    // Pega o tamanho da tela usando o MediaQuery
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    
    // Considera visível se pelo menos 50% do card está na tela
    final double visibleThreshold = box.size.height * 0.5;
    final bool isVisible = position.dy >= -visibleThreshold &&
        position.dy <= screenHeight;

    if (isVisible != _isVisible) {
      setState(() {
        _isVisible = isVisible;
      });
      _audioService.handleVisibilityChanged(widget.trackId, isVisible, widget.audioUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _checkVisibility();
        return false;
      },
      child: Container(
        key: _key,
        child: widget.child,
      ),
    );
  }
} 