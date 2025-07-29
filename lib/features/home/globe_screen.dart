import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/global_event.dart';
import '../../widgets/true_3d_globe.dart';  // Voltando para o True3DGlobe
import '../../theme/colors.dart';
import 'package:url_launcher/url_launcher.dart'; // Added for launching maps
import '../events/event_details_screen.dart'; // Added for event details screen

class GlobeScreen extends StatefulWidget {
  const GlobeScreen({super.key});

  @override
  State<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends State<GlobeScreen> with TickerProviderStateMixin {
 
  bool _showEvents = true;
  bool _isNightMode = false;
  bool _isAutoRotating = true;
  bool _showUI = true;
  
  double _rotationX = 0.0;
  double _rotationY = 0.0;
  double _zoom = 1.0;

  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _dayNightController;
  
  // Dados globais
  final List<GlobalEvent> _events = GlobalEvent.getMockEvents();
  
  // Filtros
  String _selectedFilter = 'all';
  final List<String> _filterOptions = ['all', 'live', 'concerts', 'festivals'];

  // Adicionar controlador para o campo de pesquisa
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchExpanded = false;

  // Adicionar variável para eventos filtrados
  List<GlobalEvent> _filteredEvents = [];

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _filteredEvents = _events;  // Inicializar com todos os eventos
  }

  void _initAnimations() {
    // Rotação automática mais suave
    _rotationController = AnimationController(
      duration: const Duration(seconds: 120),  // Mais lento para parecer mais realista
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
    // Animação suave para reset
    final rotXTween = Tween<double>(begin: _rotationX, end: 0.0);
    final rotYTween = Tween<double>(begin: _rotationY, end: 0.0);
    final zoomTween = Tween<double>(begin: _zoom, end: 1.0);

    AnimationController resetController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    Animation<double> rotXAnimation = rotXTween.animate(
      CurvedAnimation(parent: resetController, curve: Curves.easeInOutCubic),
    );
    Animation<double> rotYAnimation = rotYTween.animate(
      CurvedAnimation(parent: resetController, curve: Curves.easeInOutCubic),
    );
    Animation<double> zoomAnimation = zoomTween.animate(
      CurvedAnimation(parent: resetController, curve: Curves.easeInOutCubic),
    );

    resetController.addListener(() {
      setState(() {
        _rotationX = rotXAnimation.value;
        _rotationY = rotYAnimation.value;
        _zoom = zoomAnimation.value;
      });
    });

    resetController.forward().then((_) => resetController.dispose());
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Melhor controle de zoom
      if (details.scale != 1.0) {
        final newZoom = (_zoom * details.scale).clamp(0.5, 2.0);
        // Suavizar a transição do zoom
        _zoom = _zoom + (newZoom - _zoom) * 0.1;
      }
      
      // Rotação mais suave
      if (!_isAutoRotating && details.focalPointDelta != Offset.zero) {
        _rotationY += details.focalPointDelta.dx * 0.005;  // Mais lento para melhor controle
        _rotationX -= details.focalPointDelta.dy * 0.005;
        // Limitar rotação vertical para evitar que o globo "vire"
        _rotationX = _rotationX.clamp(-math.pi / 3, math.pi / 3);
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
              
              // Banner do evento
              Container(
                height: 200,
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: NetworkImage(event.imageUrl),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(50),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Gradiente de fundo
                    Container(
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
                    ),
                    // Contador regressivo
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(150),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withAlpha(50),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.timer_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              event.timeUntilStartFormatted,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ).animate(onPlay: (controller) => controller.repeat())
                        .shimmer(
                          duration: 2000.ms,
                          color: Colors.white.withAlpha(50),
                        ),
                    ),
                    // Badges existentes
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
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(50),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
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
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withAlpha(50),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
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
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            event.artists.join(" • "),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              shadows: [
                                Shadow(
                                  color: Colors.black,
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                      // Card de localização com botão do Maps
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.withAlpha(76)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.location_on, color: Colors.white, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        event.venue,
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        event.formattedLocation,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              event.address,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  launchUrl(Uri.parse(event.googleMapsUrl));
                                },
                                icon: const Icon(Icons.map),
                                label: const Text('Ver no Google Maps'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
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
                      const SizedBox(height: 16),
                      _buildRealisticInfoCard(
                        'Data',
                        event.formattedDateTime,
                        Icons.schedule,
                        Colors.blue,
                      ),
                      _buildRealisticInfoCard('Preço', event.formattedPrice, Icons.attach_money, Colors.green),
                      _buildRealisticInfoCard('Ocupação', event.occupancyPercentage, Icons.people, Colors.orange),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EventDetailsScreen(event: event),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility),
                          label: const Text('Ver Sobre'),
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
    // Primeiro aplicar filtro de tipo (todos, ao vivo, shows, festivais)
    List<GlobalEvent> events = _events.where((event) {
      switch (_selectedFilter) {
        case 'live':
          return event.isLive;
        case 'concerts':
          return event.type == EventType.concert;
        case 'festivals':
          return event.type == EventType.festival;
        default:
          return true;
      }
    }).toList();

    // Depois aplicar filtro de busca por texto
    if (_searchController.text.isNotEmpty) {
      final searchTerms = _searchController.text.toLowerCase().split(' ');
      events = events.where((event) {
        // Campos a serem pesquisados
        final searchableFields = [
          event.title.toLowerCase(),                    // Nome do show
          ...event.artists.map((a) => a.toLowerCase()), // Nomes dos artistas
          event.venue.toLowerCase(),                    // Local
          event.city.toLowerCase(),                     // Cidade
          event.country.toLowerCase(),                  // País
          event.address.toLowerCase(),                  // Endereço completo
        ];

        // Verificar se todos os termos de busca estão presentes em pelo menos um dos campos
        return searchTerms.every((term) {
          return searchableFields.any((field) => field.contains(term));
        });
      }).toList();
    }

    return events;
  }

  void _updateFilters() {
    setState(() {
      _filteredEvents = _getFilteredEvents();
    });
  }

  // Atualizar o placeholder do campo de busca
  Widget _buildSearchField() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: _isSearchExpanded ? 50 : 0,
      margin: EdgeInsets.only(
        top: _isSearchExpanded ? 8 : 0,
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: _isSearchExpanded ? 1.0 : 0.0,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: AppColors.primary.withAlpha(50),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 16),
              Icon(
                Icons.location_on,
                color: Colors.white.withAlpha(150),
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Buscar por artista, evento, local ou cidade...',
                    hintStyle: TextStyle(
                      color: Colors.white.withAlpha(100),
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onChanged: (value) {
                    _updateFilters();
                  },
                ),
              ),
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Colors.white.withAlpha(150),
                    size: 18,
                  ),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _updateFilters();
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _filteredEvents.length,
      itemBuilder: (context, index) {
        final event = _filteredEvents[index];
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
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _rotationController.dispose();
    _pulseController.dispose();
    _dayNightController.dispose();
    super.dispose();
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
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isActive 
            ? AppColors.primary.withAlpha(200)
            : const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive 
              ? AppColors.primary 
              : Colors.white.withAlpha(30),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isActive
                ? AppColors.primary.withAlpha(40)
                : Colors.black.withAlpha(40),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isActive
                  ? AppColors.primary.withAlpha(255)
                  : Colors.white.withAlpha(15),
                isActive
                  ? AppColors.primary.withAlpha(200)
                  : Colors.transparent,
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isActive ? Colors.white : Colors.white70,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.white70,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomInfoBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withAlpha(50),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(60),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withAlpha(15),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            Icons.public,
            color: AppColors.primary,
            size: 16,
          ),
          const SizedBox(width: 12),
          Text(
            'Zoom: ${(_zoom * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              color: Colors.white.withAlpha(180),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isAutoRotating ? AppColors.primary : Colors.white30,
                  boxShadow: [
                    if (_isAutoRotating)
                      BoxShadow(
                        color: AppColors.primary.withAlpha(100),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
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
        ],
      ),
    );
  }

  // Atualizar o método que constrói a barra de filtros
  Widget _buildFilterBar() {
    return Container(
      margin: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 16,
        right: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Barra de filtros
          Container(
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
                IconButton(
                  icon: Icon(
                    _isSearchExpanded ? Icons.close : Icons.search,
                    color: _isSearchExpanded ? AppColors.primary : Colors.white70,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSearchExpanded = !_isSearchExpanded;
                      if (!_isSearchExpanded) {
                        _searchController.clear();
                      }
                    });
                  },
                ),
              ],
            ),
          ),
          // Campo de busca expansível
          _buildSearchField(),
        ],
      ),
    );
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

            // GLOBO 3D VERDADEIRO E REDONDO 🌍
            Center(
              child: GestureDetector(
                onScaleUpdate: _onScaleUpdate,
                onDoubleTap: () {
                  if (!_showUI) {
                    setState(() => _showUI = true);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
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
                  child: True3DGlobe(
                    radius: MediaQuery.of(context).size.width * 0.35 * _zoom,
                    rotationX: _rotationX,
                    rotationY: _rotationY,
                    zoom: _zoom,
                    isNightMode: _isNightMode,
                    showContinents: true,
                    onTap: (lat, lng) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Coordenadas: ${lat.toStringAsFixed(2)}°, ${lng.toStringAsFixed(2)}°'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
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
              _buildFilterBar(),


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
                              '${_filteredEvents.length}',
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
                        child: _buildEventsList(),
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
                child: _buildBottomInfoBar(),
              ),
            ],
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
      final lat = event.latitude * math.pi / 180;
      final lng = (event.longitude * math.pi / 180) + _rotationY;
      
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