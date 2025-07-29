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

class _HomeScreenState extends State<HomeScreen> {
  final MapController _mapController = MapController();
  String? _selectedUserId;
  String? _errorMessage;
  
  // Localização inicial (será atualizada com a localização real do usuário)
  static const LatLng _defaultLocation = LatLng(-23.5505, -46.6333); // São Paulo
  LatLng _currentLocation = _defaultLocation;

  // Exemplo de usuários para demonstração
  final List<MapUser> _users = [
    MapUser(
      id: '1',
      name: 'Maria',
      location: LatLng(-23.5505, -46.6333),
      currentTrack: CurrentTrack(
        title: 'Envolver',
        artist: 'Anitta',
        streamingService: 'Spotify',
      ),
      mood: 'Animada 💃',
    ),
    MapUser(
      id: '2',
      name: 'João',
      location: LatLng(-23.5515, -46.6343),
      currentTrack: CurrentTrack(
        title: 'Chico',
        artist: 'Luísa Sonza',
        streamingService: 'Apple Music',
      ),
      mood: 'Apaixonado ❤️',
    ),
    MapUser(
      id: '3',
      name: 'Ana',
      location: LatLng(-23.5495, -46.6323),
      currentTrack: CurrentTrack(
        title: 'Mil Veces',
        artist: 'Lagum',
        streamingService: 'Spotify',
      ),
      mood: 'Relaxada 😌',
    ),
  ];

  @override
  void initState() {
    super.initState();
    debugPrint('HomeScreen - initState');
    _requestLocationPermission();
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
            ),
            children: [
              // Camada de tiles do OpenStreetMap
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.wavy',
              ),
              
              // Marcadores dos usuários
              MarkerLayer(
                markers: [
                  // Marcador da localização atual
                  Marker(
                    point: _currentLocation,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.my_location,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  
                  // Marcadores dos usuários
                  ..._users.map((user) => Marker(
                    point: user.location,
                    child: GestureDetector(
                      onTap: () => _onMarkerTapped(user.id),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha((0.2 * 255).round()),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.music_note,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  )),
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