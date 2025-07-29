import 'package:flutter/material.dart';
import '../../components/cards/music_bubble.dart';
import '../../models/map_user.dart';
import 'package:latlong2/latlong.dart';

class FeedScreen extends StatelessWidget {
  // Usando os mesmos dados mockados do mapa por enquanto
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
    MapUser(
      id: '4',
      name: 'Pedro',
      profileImage: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
      location: LatLng(-23.5525, -46.6353),
      currentTrack: CurrentTrack(
        title: 'Idiota',
        artist: 'Jão',
        streamingService: 'Spotify',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273a3a7c2819c7f76326d51a5ca',
      ),
      mood: 'Reflexivo 🤔',
    ),
    MapUser(
      id: '5',
      name: 'Julia',
      profileImage: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
      location: LatLng(-23.5535, -46.6363),
      currentTrack: CurrentTrack(
        title: 'Vermelho',
        artist: 'Gloria Groove',
        streamingService: 'Apple Music',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b27308e30ab6a58dad9849f0984e',
      ),
      mood: 'Poderosa 👑',
    ),
  ];

  FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar bonita com gradiente
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFF4D8D), // Rosa principal
                    Color(0xFFFF85A1), // Rosa secundário
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const FlexibleSpaceBar(
                title: Text(
                  'Feed Musical',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
              ),
            ),
          ),
          
          // Lista de pessoas ouvindo música
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final user = _users[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: MusicBubble(
                      user: user,
                      isExpanded: true,
                      onTap: () {}, // No feed, os cards já começam expandidos
                    ),
                  );
                },
                childCount: _users.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 