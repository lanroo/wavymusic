import 'package:flutter/material.dart';
import '../theme/colors.dart';

class MusicVisualizer extends StatefulWidget {
  final String energy;
  final bool isPlaying;

  const MusicVisualizer({
    super.key,
    required this.energy,
    this.isPlaying = true,
  });

  @override
  State<MusicVisualizer> createState() => _MusicVisualizerState();
}

class _MusicVisualizerState extends State<MusicVisualizer> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;
  final int _barCount = 4;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _controllers = List.generate(
      _barCount,
      (index) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 600 + (index * 100)),
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.3,
        end: 1.0,
      ).animate(
        CurvedAnimation(
          parent: controller,
          curve: Curves.easeInOut,
        ),
      );
    }).toList();

    // Inicia as animações em loop
    for (var controller in _controllers) {
      controller.repeat(reverse: true);
    }

    // Ajusta a velocidade baseado na energia
    _updateSpeed();
  }

  void _updateSpeed() {
    double speedMultiplier;
    switch (widget.energy.toLowerCase()) {
      case 'high':
        speedMultiplier = 1.0;
        break;
      case 'medium':
        speedMultiplier = 0.7;
        break;
      case 'chill':
        speedMultiplier = 0.5;
        break;
      default:
        speedMultiplier = 0.3;
    }

    for (var controller in _controllers) {
      controller.duration = Duration(milliseconds: (600 / speedMultiplier).round());
    }
  }

  @override
  void didUpdateWidget(MusicVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.energy != widget.energy) {
      _updateSpeed();
    }
    if (oldWidget.isPlaying != widget.isPlaying) {
      widget.isPlaying ? _resumeAnimations() : _pauseAnimations();
    }
  }

  void _resumeAnimations() {
    for (var controller in _controllers) {
      controller.repeat(reverse: true);
    }
  }

  void _pauseAnimations() {
    for (var controller in _controllers) {
      controller.stop();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_barCount, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1),
              width: 3,
              height: 20 * _animations[index].value,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(5),
              ),
            );
          },
        );
      }),
    );
  }
} 