import 'package:flutter/material.dart';
import '../../components/cards/music_bubble.dart';
import '../../models/map_user.dart';
import '../../theme/colors.dart';
import '../profile/profile_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/settings_screen.dart';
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withAlpha((0.2 * 255).round()),
                  width: 2,
                ),
                image: const DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
        title: Column(
          children: [
            const Text(
              'Feed',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'São Paulo, SP',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          // Botão de notificações
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                  );
                },
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: AppColors.text,
                ),
              ),
              // Indicador de notificação
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          // Botão de configurações
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: const Icon(
              Icons.settings_outlined,
              color: AppColors.text,
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: AppColors.primary.withAlpha((0.1 * 255).round()),
            height: 1,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 20,
        ),
        itemCount: _users.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final user = _users[index];
          return MusicBubble(
            user: user,
            isExpanded: true,
            onTap: () {},
          );
        },
      ),
    );
  }
} 