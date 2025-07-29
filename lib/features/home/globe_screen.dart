import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/map_user.dart';
import '../../models/global_event.dart';
import '../../models/global_location.dart';
import '../../models/music_event.dart';
import '../../theme/colors.dart';

class GlobeScreen extends StatefulWidget {
  const GlobeScreen({super.key});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> with TickerProviderStateMixin {
  bool _showEvents = true;
  bool _showUsers = true;
  bool _isNightMode = false;
  double _rotationAngle = 0.0;
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  final List<GlobalLocation> _locations = GlobalLocation.getMockLocations();
  final List<GlobalEvent> _events = GlobalEvent.getMockEvents();
  // TODO: Adicionar usuários globais mockados

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _rotationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _rotationController.addListener(() {
      setState(() {
        _rotationAngle = _rotationController.value * 2 * math.pi;
      });
    });
  }

  void _showLocationInfo(GlobalLocation location) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.8,
        minChildSize: 0.3,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                                                 color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.location_city,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.city,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            '${location.country} ${location.countryCode}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildInfoCard('População', _formatNumber(location.population), Icons.people),
                _buildInfoCard('Idiomas', location.languages.join(", "), Icons.language),
                _buildInfoCard('Fuso horário', location.timezone, Icons.schedule),
                _buildInfoCard('Hora local', location.localTime, Icons.access_time),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Fechar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEventInfo(GlobalEvent event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (event.imageUrl != null)
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(event.imageUrl!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getEventColor(event),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        event.type.displayName,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (event.isLive)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'AO VIVO',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  event.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  event.artists.join(", "),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  event.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                _buildInfoCard('Local', event.venue, Icons.location_on),
                _buildInfoCard('Data', event.timeUntilStartFormatted, Icons.schedule),
                _buildInfoCard('Preço', event.formattedPrice, Icons.attach_money),
                _buildInfoCard('Ocupação', event.occupancyPercentage, Icons.people),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Fechar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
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

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Color(0xFF1a1a2e),
              Color(0xFF16213e),
              Color(0xFF0f0f23),
            ],
            stops: [0.0, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Fundo estrelado
            ...List.generate(50, (index) {
              final random = math.Random(index);
              return Positioned(
                left: random.nextDouble() * MediaQuery.of(context).size.width,
                top: random.nextDouble() * MediaQuery.of(context).size.height,
                child: Container(
                  width: random.nextDouble() * 3 + 1,
                  height: random.nextDouble() * 3 + 1,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                )
                .animate(onPlay: (controller) => controller.repeat())
                .fadeIn(duration: Duration(milliseconds: (random.nextDouble() * 2000 + 1000).round()))
                .fadeOut(duration: Duration(milliseconds: (random.nextDouble() * 2000 + 1000).round())),
              );
            }),

            // Globo principal
            Center(
              child: Transform.rotate(
                angle: _rotationAngle,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.7,
                  height: MediaQuery.of(context).size.width * 0.7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [
                        Color(0xFF4facfe),
                        Color(0xFF00f2fe),
                        Color(0xFF1e3c72),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
                                          boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withAlpha(76),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                  ),
                  child: Stack(
                    children: [
                      // Continentes simulados
                      ...List.generate(6, (index) {
                        final random = math.Random(index * 100);
                        return Positioned(
                          left: random.nextDouble() * MediaQuery.of(context).size.width * 0.5,
                          top: random.nextDouble() * MediaQuery.of(context).size.width * 0.5,
                          child: Container(
                            width: random.nextDouble() * 40 + 20,
                            height: random.nextDouble() * 30 + 15,
                            decoration: BoxDecoration(
                              color: _isNightMode ? 
                                  const Color(0xFF2d5016) : 
                                  const Color(0xFF4a7c59),
                              borderRadius: BorderRadius.circular(random.nextDouble() * 15 + 5),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Marcadores de eventos e localizações
            ..._buildMarkers(),

            // Painel de controles
            Positioned(
              right: 16,
              bottom: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildControlButton(
                    icon: Icons.event,
                    isActive: _showEvents,
                    onPressed: () => setState(() => _showEvents = !_showEvents),
                    heroTag: "events",
                  ),
                  const SizedBox(height: 8),
                  _buildControlButton(
                    icon: Icons.people,
                    isActive: _showUsers,
                    onPressed: () => setState(() => _showUsers = !_showUsers),
                    heroTag: "users",
                  ),
                  const SizedBox(height: 8),
                  _buildControlButton(
                    icon: _isNightMode ? Icons.dark_mode : Icons.light_mode,
                    isActive: _isNightMode,
                    onPressed: () => setState(() => _isNightMode = !_isNightMode),
                    heroTag: "night_mode",
                  ),
                ],
              ),
            ),

            // Lista de localizações
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                width: 200,
                height: 250,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor.withAlpha(230),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(51),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.public, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Locais Globais',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _locations.length,
                        itemBuilder: (context, index) {
                          final location = _locations[index];
                          return ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: location.isDayTime ? Colors.orange : Colors.indigo,
                              child: Icon(
                                location.isDayTime ? Icons.wb_sunny : Icons.nights_stay,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              location.city,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                            ),
                            subtitle: Text(
                              '${location.localTime} • ${location.countryCode}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            onTap: () => _showLocationInfo(location),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onPressed,
    required String heroTag,
  }) {
    return FloatingActionButton(
      heroTag: heroTag,
      onPressed: onPressed,
      backgroundColor: isActive ? AppColors.primary : Colors.grey[600],
      child: Icon(icon, color: Colors.white),
    );
  }

  List<Widget> _buildMarkers() {
    List<Widget> markers = [];
    final centerX = MediaQuery.of(context).size.width / 2;
    final centerY = MediaQuery.of(context).size.height / 2;
    final radius = MediaQuery.of(context).size.width * 0.35;

    // Marcadores de eventos
    if (_showEvents) {
      for (var event in _events) {
        final angle = (event.location.longitude / 180) * math.pi + _rotationAngle;
        final x = centerX + radius * math.cos(angle);
        final y = centerY + radius * math.sin(angle) * 0.5;

        markers.add(
          Positioned(
            left: x - 8,
            top: y - 8,
            child: GestureDetector(
              onTap: () => _showEventInfo(event),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: event.isLive ? 1.0 + (_pulseController.value * 0.3) : 1.0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: _getEventColor(event),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                                                  boxShadow: [
                            BoxShadow(
                              color: _getEventColor(event).withAlpha(153),
                              blurRadius: event.isLive ? 12 : 6,
                              spreadRadius: event.isLive ? 3 : 1,
                            ),
                          ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      }
    }

    return markers;
  }
} 