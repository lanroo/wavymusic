import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/global_event.dart';
import '../../models/music_event.dart';
import '../../theme/colors.dart';

class GlobeScreen extends StatefulWidget {
  const GlobeScreen({super.key});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> with TickerProviderStateMixin {
  // Estado do globo
  bool _showEvents = true;
  bool _isNightMode = false;
  bool _isAutoRotating = true;
  bool _showUI = true;
  
  // Controles de câmera
  double _rotationX = 0.0;
  double _rotationY = 0.0;
  double _zoom = 1.0;
  double _tilt = 0.0;
  
  // Animações
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _dayNightController;
  
  // Dados globais
  final List<GlobalEvent> _events = GlobalEvent.getMockEvents();
  
  // Filtros
  String _selectedFilter = 'all';
  final List<String> _filterOptions = ['all', 'live', 'concerts', 'festivals'];

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    // Rotação automática
    _rotationController = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    );
    
    // Pulsação dos eventos
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    // Ciclo dia/noite
    _dayNightController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    );

    _rotationController.addListener(() {
      if (_isAutoRotating) {
        setState(() {
          _rotationY = _rotationController.value * 2 * math.pi;
        });
      }
    });

    if (_isAutoRotating) {
      _rotationController.repeat();
    }
  }

  void _toggleAutoRotation() {
    setState(() {
      _isAutoRotating = !_isAutoRotating;
      if (_isAutoRotating) {
        _rotationController.repeat();
      } else {
        _rotationController.stop();
      }
    });
  }

  void _resetCamera() {
    setState(() {
      _rotationX = 0.0;
      _rotationY = 0.0;
      _zoom = 1.0;
      _tilt = 0.0;
    });
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Handle zoom
      if (details.scale != 1.0) {
        _zoom = (_zoom * details.scale).clamp(0.5, 3.0);
      }
      
      // Handle rotation (pan) only if not auto-rotating
      if (!_isAutoRotating && details.focalPointDelta != Offset.zero) {
        _rotationY += details.focalPointDelta.dx * 0.01;
        _rotationX -= details.focalPointDelta.dy * 0.01;
        _rotationX = _rotationX.clamp(-math.pi / 2, math.pi / 2);
      }
    });
  }

  Widget _buildRealisticInfoCard(String label, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEventInfo(GlobalEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(76),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header do evento
              if (event.imageUrl != null)
                Container(
                  height: 200,
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: NetworkImage(event.imageUrl!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withAlpha(180),
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Badges
                        Positioned(
                          top: 16,
                          left: 16,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getEventColor(event),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  event.type.displayName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (event.isLive) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                        ),
                                      ).animate(onPlay: (controller) => controller.repeat())
                                        .fadeIn(duration: 500.ms)
                                        .fadeOut(duration: 500.ms),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'AO VIVO',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        // Título e artistas
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                event.artists.join(", "),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Detalhes do evento
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 20),
                      _buildRealisticInfoCard('Local', event.venue, Icons.location_on, Colors.red),
                      _buildRealisticInfoCard('Data', event.timeUntilStartFormatted, Icons.schedule, Colors.blue),
                      _buildRealisticInfoCard('Preço', event.formattedPrice, Icons.attach_money, Colors.green),
                      _buildRealisticInfoCard('Ocupação', event.occupancyPercentage, Icons.people, Colors.orange),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                          label: const Text('Fechar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _getEventColor(event),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Color _getEventColor(GlobalEvent event) {
    if (event.isLive) return Colors.red;
    
    switch (event.type) {
      case EventType.concert:
        return Colors.purple;
      case EventType.festival:
        return Colors.orange;
      case EventType.clubNight:
        return Colors.pink;
      case EventType.openMic:
        return Colors.blue;
      case EventType.listeningParty:
        return Colors.green;
      case EventType.releaseParty:
        return Colors.amber;
      case EventType.acoustic:
        return Colors.brown;
      case EventType.djSet:
        return Colors.indigo;
      case EventType.karaoke:
        return Colors.cyan;
      case EventType.battle:
        return Colors.deepOrange;
      case EventType.workshop:
        return Colors.teal;
      case EventType.meetup:
        return Colors.lime;
    }
  }

  List<GlobalEvent> _getFilteredEvents() {
    switch (_selectedFilter) {
      case 'live':
        return _events.where((event) => event.isLive).toList();
      case 'concerts':
        return _events.where((event) => event.type == EventType.concert).toList();
      case 'festivals':
        return _events.where((event) => event.type == EventType.festival).toList();
      default:
        return _events;
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _dayNightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              const Color(0xFF0A0E27),
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
              Colors.black,
            ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Campo de estrelas
            ...List.generate(100, (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * MediaQuery.of(context).size.width,
                top: random.nextDouble() * MediaQuery.of(context).size.height,
                child: Container(
                  width: random.nextDouble() * 2 + 0.5,
                  height: random.nextDouble() * 2 + 0.5,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((random.nextDouble() * 255).round()),
                    shape: BoxShape.circle,
                  ),
                )
                .animate(onPlay: (controller) => controller.repeat())
                .fadeIn(
                  duration: Duration(milliseconds: (random.nextDouble() * 3000 + 1000).round()),
                )
                .fadeOut(
                  duration: Duration(milliseconds: (random.nextDouble() * 3000 + 1000).round()),
                ),
              );
            }),

            // Globo principal com controles de gestos
            Center(
              child: GestureDetector(
                onScaleUpdate: _onScaleUpdate,
                onDoubleTap: () {
                  // Toque duplo reativa a UI se estiver oculta
                  if (!_showUI) {
                    setState(() => _showUI = true);
                  }
                },
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateX(_rotationX + _tilt)
                    ..rotateY(_rotationY)
                    ..scale(_zoom),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: MediaQuery.of(context).size.width * 0.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        center: const Alignment(-0.3, -0.3),
                        radius: 0.8,
                        colors: _isNightMode ? [
                          const Color(0xFF1e3c72),
                          const Color(0xFF2a5298),
                          const Color(0xFF0f2027),
                          const Color(0xFF000000),
                        ] : [
                          const Color(0xFF4facfe),
                          const Color(0xFF00f2fe),
                          const Color(0xFF1e3c72),
                          const Color(0xFF0a1428),
                        ],
                        stops: const [0.0, 0.4, 0.8, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(100),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                        BoxShadow(
                          color: Colors.white.withAlpha(25),
                          blurRadius: 60,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Stack(
                        children: [
                          // Continentes realistas
                          ...List.generate(12, (index) {
                            final random = math.Random(index * 50);
                            final isLand = random.nextBool();
                            return Positioned(
                              left: random.nextDouble() * MediaQuery.of(context).size.width * 0.6,
                              top: random.nextDouble() * MediaQuery.of(context).size.width * 0.6,
                              child: Transform.rotate(
                                angle: random.nextDouble() * 2 * math.pi,
                                child: Container(
                                  width: random.nextDouble() * 60 + 30,
                                  height: random.nextDouble() * 40 + 20,
                                  decoration: BoxDecoration(
                                    color: isLand 
                                        ? (_isNightMode 
                                            ? const Color(0xFF2d3748)
                                            : const Color(0xFF68d391))
                                        : null,
                                    borderRadius: BorderRadius.circular(random.nextDouble() * 20 + 10),
                                  ),
                                ),
                              ),
                            );
                          }),
                          
                          // Overlay de atmosfera
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                center: const Alignment(-0.2, -0.2),
                                radius: 1.2,
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withAlpha(15),
                                  Colors.blue.withAlpha(30),
                                ],
                                stops: const [0.0, 0.8, 1.0],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Marcadores 3D de eventos
            ..._build3DMarkers(),



            // Dica visual quando UI estiver oculta
            if (!_showUI)
              Positioned(
                bottom: 100,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(150),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withAlpha(100)),
                    ),
                    child: const Text(
                      '👆 Toque duplo para mostrar controles',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  )
                  .animate(onPlay: (controller) => controller.repeat(reverse: true))
                  .fadeIn(duration: 1500.ms)
                  .fadeOut(duration: 1500.ms),
                ),
              ),

            // Painel de controles profissional (sempre visível)
            Positioned(
              right: 16,
              top: MediaQuery.of(context).size.height * 0.3,
              child: Column(
                children: [
                  _buildProfessionalControl(
                    icon: _isAutoRotating ? Icons.pause : Icons.play_arrow,
                    label: _isAutoRotating ? 'Pausar' : 'Girar',
                    onTap: _toggleAutoRotation,
                  ),
                  const SizedBox(height: 12),
                  _buildProfessionalControl(
                    icon: Icons.refresh,
                    label: 'Reset',
                    onTap: _resetCamera,
                  ),
                  const SizedBox(height: 12),
                  _buildProfessionalControl(
                    icon: _showEvents ? Icons.event : Icons.event_busy,
                    label: 'Eventos',
                    onTap: () => setState(() => _showEvents = !_showEvents),
                    isActive: _showEvents,
                  ),
                  const SizedBox(height: 12),
                  _buildProfessionalControl(
                    icon: _isNightMode ? Icons.light_mode : Icons.dark_mode,
                    label: _isNightMode ? 'Dia' : 'Noite',
                    onTap: () => setState(() => _isNightMode = !_isNightMode),
                    isActive: _isNightMode,
                  ),
                  const SizedBox(height: 12),
                  _buildProfessionalControl(
                    icon: _showUI ? Icons.visibility : Icons.visibility_off,
                    label: 'UI',
                    onTap: () => setState(() => _showUI = !_showUI),
                    isActive: _showUI,
                  ),
                ],
              ),
            ),

            // Interface estilo Google Earth
            if (_showUI) ...[
              // Barra de filtros no topo
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 16,
                right: 16,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(180),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: AppColors.primary.withAlpha(100)),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      const Icon(Icons.filter_list, color: Colors.white70, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _filterOptions.map((filter) {
                              final isSelected = _selectedFilter == filter;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedFilter = filter),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _getFilterLabel(filter),
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white70,
                                      fontSize: 12,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),



              // Painel de localizações (esquerda)
              Positioned(
                left: 16,
                bottom: 100,
                child: Container(
                  width: 280,
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(200),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withAlpha(100)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(100),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(200),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.public, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Eventos Musicais Globais',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${_getFilteredEvents().length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Lista de eventos
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _getFilteredEvents().length,
                          itemBuilder: (context, index) {
                            final event = _getFilteredEvents()[index];
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(10),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                leading: Stack(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: _getEventColor(event),
                                      child: Icon(
                                        event.type.iconData,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (event.isLive)
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                        ).animate(onPlay: (controller) => controller.repeat())
                                          .scale(begin: const Offset(1.0, 1.0), end: const Offset(1.3, 1.3))
                                          .then()
                                          .scale(begin: const Offset(1.3, 1.3), end: const Offset(1.0, 1.0)),
                                      ),
                                  ],
                                ),
                                title: Text(
                                  event.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${event.artists.first} • ${event.venue}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Text(
                                  event.timeUntilStartFormatted,
                                  style: TextStyle(
                                    color: event.isLive ? Colors.red : Colors.white60,
                                    fontSize: 10,
                                    fontWeight: event.isLive ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                                onTap: () => _showEventInfo(event),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Informações de controle (bottom)
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(180),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: AppColors.primary.withAlpha(100)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Zoom: ${(_zoom * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        'Eventos: ${_getFilteredEvents().length}',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        _isAutoRotating ? 'Auto-Rotação: ON' : 'Manual',
                        style: TextStyle(
                          color: _isAutoRotating ? AppColors.primary : Colors.white70,
                          fontSize: 12,
                          fontWeight: _isAutoRotating ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProfessionalControl({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withAlpha(200) : Colors.black.withAlpha(180),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isActive ? AppColors.primary : Colors.white.withAlpha(76),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(100),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.white70,
              size: 20,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white70,
                fontSize: 8,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'all':
        return 'Todos';
      case 'live':
        return 'Ao Vivo';
      case 'concerts':
        return 'Shows';
      case 'festivals':
        return 'Festivais';
      default:
        return filter;
    }
  }

  List<Widget> _build3DMarkers() {
    List<Widget> markers = [];
    final filteredEvents = _getFilteredEvents();
    final center = MediaQuery.of(context).size / 2;
    final radius = MediaQuery.of(context).size.width * 0.4 * _zoom;

    for (var event in filteredEvents) {
      if (!_showEvents) continue;

      // Cálculo 3D da posição
      final lat = event.location.latitude * math.pi / 180;
      final lng = (event.location.longitude * math.pi / 180) + _rotationY;
      
      final x = center.width + radius * math.cos(lat) * math.sin(lng);
      final y = center.height - radius * math.sin(lat) * math.cos(_rotationX) - 
                radius * math.cos(lat) * math.cos(lng) * math.sin(_rotationX);
      final z = radius * math.cos(lat) * math.cos(lng) * math.cos(_rotationX) -
                radius * math.sin(lat) * math.sin(_rotationX);

      // Só mostrar marcadores na frente do globo
      if (z > 0) {
        final scale = 1.0 + (z / radius) * 0.5;
        
        markers.add(
          Positioned(
            left: x - 12,
            top: y - 12,
            child: Transform.scale(
              scale: scale,
              child: GestureDetector(
                onTap: () => _showEventInfo(event),
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulseScale = event.isLive 
                        ? 1.0 + (_pulseController.value * 0.4) 
                        : 1.0;
                    
                    return Transform.scale(
                      scale: pulseScale,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: _getEventColor(event),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: _getEventColor(event).withAlpha(180),
                              blurRadius: event.isLive ? 20 : 10,
                              spreadRadius: event.isLive ? 5 : 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          event.type.iconData,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      }
    }

    return markers;
  }
} 