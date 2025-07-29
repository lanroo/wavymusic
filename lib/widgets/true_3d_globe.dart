import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class True3DGlobe extends StatefulWidget {
  final double radius;
  final Function(double lat, double lng)? onTap;
  final bool showContinents;
  final bool isNightMode;
  final double rotationX;
  final double rotationY;
  final double zoom;

  const True3DGlobe({
    super.key,
    this.radius = 150.0,
    this.onTap,
    this.showContinents = true,
    this.isNightMode = false,
    this.rotationX = 0.0,
    this.rotationY = 0.0,
    this.zoom = 1.0,
  });

  @override
  State<True3DGlobe> createState() => _True3DGlobeState();
}

class _True3DGlobeState extends State<True3DGlobe> {
  ui.Image? _earthTexture;
  ui.Image? _nightTexture;
  final List<Vertex3D> _sphereVertices = [];
  final List<Triangle3D> _sphereTriangles = [];
  
  @override
  void initState() {
    super.initState();
    _loadTextures();
    _generateOptimizedSphereGeometry();
  }

  Future<void> _loadTextures() async {
    // Carregar texturas da Terra (você pode usar assets locais ou da NASA)
    try {
      _earthTexture = await _loadImageFromAsset('assets/2k_earth_daymap.jpg');
      _nightTexture = await _loadImageFromAsset('assets/2k_earth_nightmap.jpg');
      setState(() {});
    } catch (e) {
      // Fallback para cores sólidas se as texturas não carregarem
             // Fallback silencioso para cores se texturas não carregarem
    }
  }

  Future<ui.Image> _loadImageFromAsset(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Completer<ui.Image> completer = Completer();
    ui.decodeImageFromList(Uint8List.view(data.buffer), (ui.Image img) {
      completer.complete(img);
    });
    return completer.future;
  }

  void _generateOptimizedSphereGeometry() {
    _sphereVertices.clear();
    _sphereTriangles.clear();

    // Reduzir a resolução para melhor performance
    const int latDivisions = 24; // Reduzido de 30
    const int lngDivisions = 48; // Reduzido de 60
    const double radius = 1.0;

    // Pré-calcular valores trigonométricos
    final List<double> sinTheta = List.generate(
      latDivisions + 1,
      (i) => math.sin((i / latDivisions) * math.pi),
    );
    final List<double> cosTheta = List.generate(
      latDivisions + 1,
      (i) => math.cos((i / latDivisions) * math.pi),
    );
    final List<double> sinPhi = List.generate(
      lngDivisions + 1,
      (i) => math.sin((i / lngDivisions) * 2 * math.pi),
    );
    final List<double> cosPhi = List.generate(
      lngDivisions + 1,
      (i) => math.cos((i / lngDivisions) * 2 * math.pi),
    );

    // Gerar vértices usando valores pré-calculados
    for (int lat = 0; lat <= latDivisions; lat++) {
      for (int lng = 0; lng <= lngDivisions; lng++) {
        final x = radius * sinTheta[lat] * cosPhi[lng];
        final y = radius * cosTheta[lat];
        final z = radius * sinTheta[lat] * sinPhi[lng];

        final u = lng / lngDivisions;
        final v = lat / latDivisions;

        final latitude = 90 - (lat / latDivisions * 180);
        final longitude = (lng / lngDivisions * 360) - 180;

        _sphereVertices.add(Vertex3D(
          position: Vector3D(x, y, z),
          textureCoord: Vector2D(u, v),
          latitude: latitude,
          longitude: longitude,
        ));
      }
    }

    // Otimizar geração de triângulos
    for (int lat = 0; lat < latDivisions; lat++) {
      for (int lng = 0; lng < lngDivisions; lng++) {
        final int first = lat * (lngDivisions + 1) + lng;
        final int second = first + lngDivisions + 1;

        // Pular triângulos próximos aos polos
        if (lat > 0 && lat < latDivisions - 1) {
          _sphereTriangles.add(Triangle3D([
            _sphereVertices[first],
            _sphereVertices[second],
            _sphereVertices[first + 1],
          ]));

          _sphereTriangles.add(Triangle3D([
            _sphereVertices[second],
            _sphereVertices[second + 1],
            _sphereVertices[first + 1],
          ]));
        } else {
          // Menos triângulos nos polos
          if (lat == 0) {
            _sphereTriangles.add(Triangle3D([
              _sphereVertices[first],
              _sphereVertices[second],
              _sphereVertices[first + 1],
            ]));
          } else if (lat == latDivisions - 1) {
            _sphereTriangles.add(Triangle3D([
              _sphereVertices[second],
              _sphereVertices[second + 1],
              _sphereVertices[first + 1],
            ]));
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Efeito de atmosfera (glow)
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = constraints.biggest;
              return CustomPaint(
                size: size,
                painter: AtmospherePainter(
                  isNightMode: widget.isNightMode,
                  radius: widget.radius,
                ),
              );
            },
          ),
        ),
        // Estrelas de fundo (quando em modo noturno)
        if (widget.isNightMode)
          Positioned.fill(
            child: CustomPaint(
              painter: StarfieldPainter(),
            ),
          ),
        // Globo principal
        GestureDetector(
          onTapDown: (details) => _handleTap(details.localPosition),
          child: CustomPaint(
            size: Size(widget.radius * 2, widget.radius * 2),
            painter: Globe3DPainter(
              triangles: _sphereTriangles,
              earthTexture: _earthTexture,
              nightTexture: _nightTexture,
              radius: widget.radius,
              rotationX: widget.rotationX,
              rotationY: widget.rotationY,
              zoom: widget.zoom,
              isNightMode: widget.isNightMode,
              showContinents: widget.showContinents,
            ),
          ),
        ),
      ],
    );
  }

  void _handleTap(Offset localPosition) {
    if (widget.onTap == null) return;

    // Converter posição do toque para coordenadas 3D no globo
    final center = Offset(widget.radius, widget.radius);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    final distance = math.sqrt(dx * dx + dy * dy);

    if (distance <= widget.radius) {
      // Converter para coordenadas esféricas
      final dz = math.sqrt(widget.radius * widget.radius - distance * distance);
      final x = dx / widget.radius;
      final y = -dy / widget.radius; // Inverter Y
      final z = dz / widget.radius;

      // Aplicar rotações inversas para obter coordenadas geográficas
      final rotatedPoint = _applyInverseRotation(Vector3D(x, y, z));
      
      // Converter para lat/lng
      final latitude = math.asin(rotatedPoint.y) * 180 / math.pi;
      final longitude = math.atan2(rotatedPoint.z, rotatedPoint.x) * 180 / math.pi;

      widget.onTap!(latitude, longitude);
    }
  }

  Vector3D _applyInverseRotation(Vector3D point) {
    // Aplicar rotações inversas
    return point
        .rotateX(-widget.rotationX)
        .rotateY(-widget.rotationY);
  }
}

// Classes de dados para geometria 3D
class Vector3D {
  final double x, y, z;

  const Vector3D(this.x, this.y, this.z);

  Vector3D operator +(Vector3D other) => Vector3D(x + other.x, y + other.y, z + other.z);
  Vector3D operator -(Vector3D other) => Vector3D(x - other.x, y - other.y, z - other.z);
  Vector3D operator *(double scalar) => Vector3D(x * scalar, y * scalar, z * scalar);

  double get length => math.sqrt(x * x + y * y + z * z);
  Vector3D get normalized {
    final len = length;
    return len > 0 ? Vector3D(x / len, y / len, z / len) : this;
  }

  double dot(Vector3D other) => x * other.x + y * other.y + z * other.z;
  
  Vector3D cross(Vector3D other) => Vector3D(
    y * other.z - z * other.y,
    z * other.x - x * other.z,
    x * other.y - y * other.x,
  );

  // Rotações 3D
  Vector3D rotateX(double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Vector3D(
      x,
      y * cos - z * sin,
      y * sin + z * cos,
    );
  }

  Vector3D rotateY(double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Vector3D(
      x * cos + z * sin,
      y,
      -x * sin + z * cos,
    );
  }

  Vector3D rotateZ(double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Vector3D(
      x * cos - y * sin,
      x * sin + y * cos,
      z,
    );
  }
}

class Vector2D {
  final double x, y;
  const Vector2D(this.x, this.y);
}

class Vertex3D {
  final Vector3D position;
  final Vector2D textureCoord;
  final double latitude;
  final double longitude;

  const Vertex3D({
    required this.position,
    required this.textureCoord,
    required this.latitude,
    required this.longitude,
  });
}

class Triangle3D {
  final List<Vertex3D> vertices;
  Triangle3D(this.vertices);

  Vector3D get normal {
    final v1 = vertices[1].position - vertices[0].position;
    final v2 = vertices[2].position - vertices[0].position;
    return v1.cross(v2).normalized;
  }

  Vector3D get center {
    final sum = vertices[0].position + vertices[1].position + vertices[2].position;
    return sum * (1.0 / 3.0);
  }
}

// CustomPainter para renderizar o globo 3D
class Globe3DPainter extends CustomPainter {
  final List<Triangle3D> triangles;
  final ui.Image? earthTexture;
  final ui.Image? nightTexture;
  final double radius;
  final double rotationX;
  final double rotationY;
  final double zoom;
  final bool isNightMode;
  final bool showContinents;

  Globe3DPainter({
    required this.triangles,
    this.earthTexture,
    this.nightTexture,
    required this.radius,
    this.rotationX = 0.0,
    this.rotationY = 0.0,
    this.zoom = 1.0,
    this.isNightMode = false,
    this.showContinents = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final effectiveRadius = radius * zoom;

    // Usar RenderObject para clipping
    canvas.clipRect(Offset.zero & size);

    // Calcular triângulos visíveis apenas uma vez
    final visibleTriangles = _getVisibleTriangles(size, center, effectiveRadius);

    // Renderizar triângulos em lotes
    _renderTriangleBatch(canvas, visibleTriangles, center, effectiveRadius);

    // Desenhar borda suave do globo
    _drawEnhancedGlobeOutline(canvas, center, effectiveRadius);
  }

  List<MapEntry<Triangle3D, TransformedTriangle>> _getVisibleTriangles(
    Size size,
    Offset center,
    double effectiveRadius,
  ) {
    // Calcular frustum culling (remover triângulos fora da tela)
    final visibleRect = Rect.fromLTWH(
      -effectiveRadius * 0.2,
      -effectiveRadius * 0.2,
      size.width + effectiveRadius * 0.4,
      size.height + effectiveRadius * 0.4,
    );

    return triangles.map((triangle) {
      final transformedVertices = triangle.vertices.map((vertex) {
        return vertex.position
            .rotateX(rotationX)
            .rotateY(rotationY);
      }).toList();

      final avgZ = transformedVertices.fold(0.0, (sum, v) => sum + v.z) / 3;
      
      return MapEntry(triangle, TransformedTriangle(
        originalTriangle: triangle,
        transformedVertices: transformedVertices,
        avgZ: avgZ,
      ));
    }).where((entry) {
      final transformed = entry.value;
      
      // Backface culling
      final normal = _calculateTransformedNormal(transformed.transformedVertices);
      if (normal.z <= 0) return false;

      // Frustum culling
      final screenVertices = transformed.transformedVertices.map((vertex) {
        final screenX = center.dx + vertex.x * effectiveRadius;
        final screenY = center.dy - vertex.y * effectiveRadius;
        return Offset(screenX, screenY);
      }).toList();

      return _isTriangleVisible(screenVertices, visibleRect);
    }).toList()
      ..sort((a, b) => a.value.avgZ.compareTo(b.value.avgZ));
  }

  void _renderTriangleBatch(
    Canvas canvas,
    List<MapEntry<Triangle3D, TransformedTriangle>> visibleTriangles,
    Offset center,
    double effectiveRadius,
  ) {
    // Preparar paint uma vez
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Preparar shader se houver textura
    ImageShader? dayShader;
    ImageShader? nightShader;
    if (earthTexture != null) {
      dayShader = ImageShader(
        earthTexture!,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
      );
    }
    if (nightTexture != null) {
      nightShader = ImageShader(
        nightTexture!,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
      );
    }

    // Renderizar em lotes
    for (final entry in visibleTriangles) {
      final triangle = entry.key;
      final transformed = entry.value;

      final screenVertices = transformed.transformedVertices.map((vertex) {
        final screenX = center.dx + vertex.x * effectiveRadius;
        final screenY = center.dy - vertex.y * effectiveRadius;
        return Offset(screenX, screenY);
      }).toList();

      final normal = _calculateTransformedNormal(transformed.transformedVertices);
      final lightIntensity = _calculateEnhancedLighting(normal, transformed.transformedVertices[0]);

      _drawEnhancedTriangle(
        canvas,
        screenVertices,
        triangle,
        lightIntensity,
        normal,
        paint,
        dayShader,
        nightShader,
      );
    }
  }

  Vector3D _calculateTransformedNormal(List<Vector3D> vertices) {
    final v1 = vertices[1] - vertices[0];
    final v2 = vertices[2] - vertices[0];
    return v1.cross(v2).normalized;
  }

  double _calculateEnhancedLighting(Vector3D normal, Vector3D position) {
    // Luz principal mais suave e difusa
    final sunDirection = const Vector3D(-0.2, 0.3, 1.0).normalized;
    final sunIntensity = math.max(0.15, normal.dot(sunDirection)) * 0.6;
    
    // Luz ambiente mais forte para evitar áreas muito escuras
    const ambientIntensity = 0.35;
    
    // Luz de preenchimento mais fraca
    final fillDirection = const Vector3D(0.5, -0.1, -0.3).normalized;
    final fillIntensity = math.max(0.0, normal.dot(fillDirection)) * 0.15;
    
    // Combinar luzes com limites mais restritos
    final totalIntensity = math.min(0.85, sunIntensity + ambientIntensity + fillIntensity);
    
    return totalIntensity.clamp(0.25, 0.85);
  }

  bool _isTriangleVisible(List<Offset> vertices, Rect visibleRect) {
    // Verificar se algum vértice está dentro da área visível
    return vertices.any((vertex) => visibleRect.contains(vertex));
  }

  void _drawEnhancedTriangle(
    Canvas canvas,
    List<Offset> screenVertices,
    Triangle3D triangle,
    double lightIntensity,
    Vector3D normal,
    Paint paint,
    ImageShader? dayShader,
    ImageShader? nightShader,
  ) {
    final path = Path()
      ..moveTo(screenVertices[0].dx, screenVertices[0].dy)
      ..lineTo(screenVertices[1].dx, screenVertices[1].dy)
      ..lineTo(screenVertices[2].dx, screenVertices[2].dy)
      ..close();

    if (dayShader != null && (isNightMode ? nightShader != null : true)) {
      paint.shader = isNightMode ? nightShader : dayShader;
      paint.blendMode = BlendMode.srcOver;
    }

    // Ajustar iluminação para ser ainda mais suave
    final adjustedIntensity = lightIntensity * 0.7 + 0.3;
    paint.color = paint.color.withAlpha((adjustedIntensity * 200).toInt());

    canvas.drawPath(path, paint);
  }

  void _drawEnhancedGlobeOutline(Canvas canvas, Offset center, double effectiveRadius) {
    // Borda externa suave
    final outlinePaint = Paint()
      ..color = Colors.white.withAlpha(30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

    canvas.drawCircle(center, effectiveRadius, outlinePaint);

    // Brilho interno
    final innerGlowPaint = Paint()
      ..color = Colors.white.withAlpha(10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawCircle(center, effectiveRadius - 2, innerGlowPaint);
  }

  @override
  bool shouldRepaint(Globe3DPainter oldDelegate) {
    return rotationX != oldDelegate.rotationX ||
           rotationY != oldDelegate.rotationY ||
           zoom != oldDelegate.zoom ||
           isNightMode != oldDelegate.isNightMode ||
           showContinents != oldDelegate.showContinents;
  }
}

class TransformedTriangle {
  final Triangle3D originalTriangle;
  final List<Vector3D> transformedVertices;
  final double avgZ;

  TransformedTriangle({
    required this.originalTriangle,
    required this.transformedVertices,
    required this.avgZ,
  });
} 

// Adicionar nova classe para pintar o campo de estrelas
class StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42); // Seed fixo para consistência
    final paint = Paint()..color = Colors.white;
    
    // Criar 100 estrelas com tamanhos e opacidades variadas
    for (var i = 0; i < 100; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;
      final opacity = random.nextDouble() * 0.7 + 0.3;
      
      paint.color = Colors.white.withAlpha((opacity * 255).toInt());
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 

// Novo painter para o efeito de atmosfera
class AtmospherePainter extends CustomPainter {
  final bool isNightMode;
  final double radius;

  AtmospherePainter({
    required this.isNightMode,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    // Camada de base mais escura
    final basePaint = Paint()
      ..color = (isNightMode ? Colors.blue[900]! : Colors.blue[800]!).withAlpha(5)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    
    canvas.drawCircle(center, radius * 2.0, basePaint);

    // Primeira camada de glow - mais ampla e suave
    final outerGlow = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 1.0,
        colors: [
          Colors.transparent,
          isNightMode 
            ? const Color(0xFF1A237E).withAlpha(4)
            : const Color(0xFF0D47A1).withAlpha(4),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 2.0))
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

    canvas.drawCircle(center, radius * 2.0, outerGlow);

    // Segunda camada - mais concentrada
    final innerGlow = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.7,
        colors: [
          Colors.transparent,
          isNightMode 
            ? const Color(0xFF0D47A1).withAlpha(8)
            : const Color(0xFF01579B).withAlpha(8),
          Colors.transparent,
        ],
        stops: const [0.2, 0.6, 0.9],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.5))
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);

    canvas.drawCircle(center, radius * 1.5, innerGlow);
  }

  @override
  bool shouldRepaint(AtmospherePainter oldDelegate) {
    return isNightMode != oldDelegate.isNightMode;
  }
} 