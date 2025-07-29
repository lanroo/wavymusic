import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../components/cards/music_bubble.dart';
import '../../models/map_user.dart';
import '../../theme/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  String? _selectedUserId;
  String? _errorMessage;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // Localização inicial (será atualizada com a localização real do usuário)
  static const LatLng _defaultLocation = LatLng(-23.5505, -46.6333); // São Paulo
  LatLng _currentLocation = _defaultLocation;

  // Exemplo de usuários para demonstração
  final List<MapUser> _users = [
    MapUser(
      id: '1',
      name: 'Maria',
      profileImage: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
      location: LatLng(-23.5505, -46.6333),
      currentTrack: CurrentTrack(
        title: 'Envolver',
        artist: 'Anitta',
        streamingService: 'Spotify',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273d86e3d01f44419fc41451416',
      ),
      mood: 'Animada 💃',
    ),
    MapUser(
      id: '2',
      name: 'João',
      profileImage: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      location: LatLng(-23.5515, -46.6343),
      currentTrack: CurrentTrack(
        title: 'Chico',
        artist: 'Luísa Sonza',
        streamingService: 'Apple Music',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273c0c5617f2f4b0d9c88c3c66c',
      ),
      mood: 'Apaixonado ❤️',
    ),
    MapUser(
      id: '3',
      name: 'Ana',
      profileImage: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      location: LatLng(-23.5495, -46.6323),
      currentTrack: CurrentTrack(
        title: 'Mil Veces',
        artist: 'Lagum',
        streamingService: 'Spotify',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273c0d048d8f4a72b0e986d4832',
      ),
      mood: 'Relaxada 😌',
    ),
  ];

  @override
  void initState() {
    super.initState();
    debugPrint('HomeScreen - initState');
    
    // Inicializar animação pulsante
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat(reverse: true);
    
    _requestLocationPermission();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    debugPrint('HomeScreen - Solicitando permissão de localização');
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      debugPrint('HomeScreen - Serviço de localização habilitado: $serviceEnabled');
      
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'Serviços de localização estão desativados';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('HomeScreen - Permissão atual: $permission');
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        debugPrint('HomeScreen - Nova permissão após solicitação: $permission');
        
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Permissão de localização negada';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage = 'Permissão de localização negada permanentemente';
        });
        return;
      }

      // Get current location
      debugPrint('HomeScreen - Obtendo localização atual');
      final position = await Geolocator.getCurrentPosition();
      debugPrint('HomeScreen - Localização obtida: ${position.latitude}, ${position.longitude}');
      
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _errorMessage = null;
      });
      
      _animateToCurrentLocation();
    } catch (e) {
      debugPrint('HomeScreen - Erro ao obter localização: $e');
      setState(() {
        _errorMessage = 'Erro ao obter localização: $e';
      });
    }
  }

  void _animateToCurrentLocation() {
    try {
      debugPrint('HomeScreen - Animando para localização: $_currentLocation');
      _mapController.move(_currentLocation, 15);
      debugPrint('HomeScreen - Animação concluída');
    } catch (e) {
      debugPrint('HomeScreen - Erro ao animar mapa: $e');
    }
  }

  void _onMarkerTapped(String userId) {
    debugPrint('HomeScreen - Marcador tocado: $userId');
    setState(() {
      _selectedUserId = _selectedUserId == userId ? null : userId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Mapa
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 15.0,
              maxZoom: 18.0,
              minZoom: 5.0,
              // Habilitar interações de zoom e pan
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              // Camada de tiles do OpenStreetMap com estilo personalizado
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.wavy',
                tileBuilder: (context, widget, tile) {
                  return ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      // Rosa suave com contraste
                      0.9, 0.1, 0.3, 0, 50,   // Red
                      0.1, 0.8, 0.2, 0, 30,   // Green  
                      0.2, 0.1, 0.9, 0, 50,   // Blue
                      0,   0,   0,   1, 0,    // Alpha
                    ]),
                    child: widget,
                  );
                },
              ),
              
              // Overlay rosa translúcido para suavizar
              Container(
                color: AppColors.primary.withAlpha(20),
              ),
              
              // Marcadores dos usuários
              MarkerLayer(
                markers: [
                  // Marcador da localização atual - mais bonito
                  Marker(
                    point: _currentLocation,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.shade400,
                            Colors.blue.shade600,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withAlpha(100),
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  
                  // Marcadores dos usuários - muito mais bonitos
                  ..._users.map((user) => Marker(
                    point: user.location,
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: GestureDetector(
                            onTap: () => _onMarkerTapped(user.id),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withAlpha(150),
                                    blurRadius: 20 * _pulseAnimation.value,
                                    spreadRadius: 5 * _pulseAnimation.value,
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withAlpha(100),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Foto de perfil
                                  ClipOval(
                                    child: user.profileImage != null
                                        ? Image.network(
                                            user.profileImage!,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            width: 60,
                                            height: 60,
                                            color: Colors.white.withAlpha(50),
                                            child: const Icon(
                                              Icons.person,
                                              color: Colors.white,
                                              size: 30,
                                            ),
                                          ),
                                  ),
                                  // Overlay gradiente
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary.withAlpha(100),
                                          AppColors.secondary.withAlpha(150),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                  ),
                                  // Ícone de música pequeno
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      child: const Icon(
                                        Icons.music_note,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                  // Indicador de atividade
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Colors.greenAccent,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )),
                ],
              ),
              
              // Efeitos visuais adicionais
              if (_selectedUserId != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _users.firstWhere((u) => u.id == _selectedUserId).location,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withAlpha(150),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          
          // Mensagem de erro
          if (_errorMessage != null)
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha((0.9 * 255).round()),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          
          // Balões de música
          ..._users.map((user) {
            if (_selectedUserId == user.id) {
              return Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: MusicBubble(
                  user: user,
                  isExpanded: true,
                  onTap: () => _onMarkerTapped(user.id),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          
          // Botão de localização
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: _animateToCurrentLocation,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
} 