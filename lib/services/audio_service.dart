import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentTrackId;
  bool _isPlaying = false;

  void handleVisibilityChanged(String trackId, bool isVisible, String audioUrl) async {
    if (isVisible) {
      if (_currentTrackId != trackId) {
        await stopCurrent();
        _currentTrackId = trackId;
        await _audioPlayer.play(UrlSource(audioUrl));
        _isPlaying = true;
      }
    } else if (_currentTrackId == trackId) {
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
  bool _isCheckingVisibility = false;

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
    if (!mounted || _isCheckingVisibility) return;

    _isCheckingVisibility = true;

    final RenderObject? renderObject = _key.currentContext?.findRenderObject();
    if (renderObject == null) {
      _isCheckingVisibility = false;
      return;
    }

    final RenderBox box = renderObject as RenderBox;
    final Offset position = box.localToGlobal(Offset.zero);
    
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    
    final double visibleThreshold = box.size.height * 0.7; // Aumentado para 70% de visibilidade
    final bool isVisible = position.dy >= -visibleThreshold &&
        position.dy <= screenHeight - visibleThreshold;

    if (isVisible != _isVisible) {
      setState(() {
        _isVisible = isVisible;
      });
      _audioService.handleVisibilityChanged(widget.trackId, isVisible, widget.audioUrl);
    }

    _isCheckingVisibility = false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollEndNotification) {
          // Só verifica a visibilidade quando a rolagem termina
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _checkVisibility();
          });
        }
        return false;
      },
      child: Container(
        key: _key,
        child: widget.child,
      ),
    );
  }
} 