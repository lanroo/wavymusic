import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class BlenderEarthGlobe extends StatelessWidget {
  final double radius;
  final bool isNightMode;
  final Function(double lat, double lng)? onTap;
  final bool isAutoRotating;

  const BlenderEarthGlobe({
    super.key,
    required this.radius,
    this.isNightMode = false,
    this.onTap,
    this.isAutoRotating = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: Stack(
        children: [
          // Fallback para quando o modelo não carregar
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue[900],
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withAlpha(76),  // 0.3 * 255 ≈ 76
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
          ),
          // Modelo 3D
          ModelViewer(
            src: 'assets/models/globe.glb',
            alt: "Um modelo 3D da Terra",
            ar: false,
            autoRotate: isAutoRotating,
            autoRotateDelay: 0,
            rotationPerSecond: "30deg",
            cameraControls: true,
            disableZoom: false,
            // Configurações de iluminação e ambiente
            exposure: isNightMode ? 0.5 : 1.0,
            shadowIntensity: 1,
            shadowSoftness: 1,
            environmentImage: 'assets/2k_stars.jpg',
            skyboxImage: 'assets/2k_stars.jpg',
            // Configurações de renderização
            variantName: isNightMode ? 'night' : 'day',
            orientation: "0deg 0deg 0deg",
            scale: "1 1 1",
            // Configurações de interação
            touchAction: TouchAction.panY,
            interactionPrompt: InteractionPrompt.none,
            // Configurações adicionais
            backgroundColor: Colors.transparent,
            loading: Loading.eager,
            // Manipulação de eventos
            onWebViewCreated: (controller) {
              // Podemos usar o controller para interagir com o modelo
            },
          ),
        ],
      ),
    );
  }
} 