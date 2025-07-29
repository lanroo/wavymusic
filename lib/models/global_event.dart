import 'package:flutter/material.dart';

enum EventType {
  concert,
  festival,
  clubNight,
  openMic,
  listeningParty,
  releaseParty,
  acoustic,
  djSet,
  karaoke,
  battle,
  workshop,
  meetup,
}

extension EventTypeExtension on EventType {
  String get displayName {
    switch (this) {
      case EventType.concert:
        return 'Show';
      case EventType.festival:
        return 'Festival';
      case EventType.clubNight:
        return 'Club Night';
      case EventType.openMic:
        return 'Open Mic';
      case EventType.listeningParty:
        return 'Listening Party';
      case EventType.releaseParty:
        return 'Release Party';
      case EventType.acoustic:
        return 'Acústico';
      case EventType.djSet:
        return 'DJ Set';
      case EventType.karaoke:
        return 'Karaokê';
      case EventType.battle:
        return 'Batalha';
      case EventType.workshop:
        return 'Workshop';
      case EventType.meetup:
        return 'Meetup';
    }
  }

  IconData get iconData {
    switch (this) {
      case EventType.concert:
        return Icons.music_note;
      case EventType.festival:
        return Icons.festival;
      case EventType.clubNight:
        return Icons.nightlife;
      case EventType.openMic:
        return Icons.mic;
      case EventType.listeningParty:
        return Icons.headphones;
      case EventType.releaseParty:
        return Icons.album;
      case EventType.acoustic:
        return Icons.music_note;
      case EventType.djSet:
        return Icons.album;
      case EventType.karaoke:
        return Icons.mic;
      case EventType.battle:
        return Icons.flash_on;
      case EventType.workshop:
        return Icons.school;
      case EventType.meetup:
        return Icons.groups;
    }
  }
}

class GlobalEvent {
  final String id;
  final String title;
  final List<String> artists;
  final String description;
  final String imageUrl;  // Removido o opcional (?)
  final bool isLive;
  final EventType type;
  final DateTime startTime;
  final double price;
  final String occupancyPercentage;
  
  // Informações detalhadas de localização
  final String venue;
  final String address;
  final String city;
  final String country;
  final double latitude;
  final double longitude;

  GlobalEvent({
    required this.id,
    required this.title,
    required this.artists,
    required this.description,
    required this.imageUrl,  // Agora é required
    required this.isLive,
    required this.type,
    required this.startTime,
    required this.price,
    required this.occupancyPercentage,
    required this.venue,
    required this.address,
    required this.city,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  String get formattedPrice => 'R\$ ${price.toStringAsFixed(2)}';

  String get timeUntilStartFormatted {
    final now = DateTime.now();
    final difference = startTime.difference(now);
    final days = difference.inDays;
    final hours = difference.inHours.remainder(24);
    return '${days}d ${hours}h';
  }

  String get formattedDateTime {
    // Meses em português
    const meses = [
      'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
    ];
    
    final dia = startTime.day;
    final mes = meses[startTime.month - 1];
    final hora = startTime.hour.toString().padLeft(2, '0');
    final minuto = startTime.minute.toString().padLeft(2, '0');
    
    return '$dia de $mes • $hora:$minuto';
  }

  String get formattedLocation => '$city, $country';
  String get fullAddress => '$venue\n$address\n$city, $country';

  // Método para abrir no Google Maps
  String get googleMapsUrl => 
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(venue)}&ll=$latitude,$longitude';

  // Mock data para testes
  static List<GlobalEvent> getMockEvents() {
    return [
      GlobalEvent(
        id: '1',
        title: 'Summer Sonic Festival',
        artists: ['Foo Fighters', 'The Strokes', 'Babymetal', 'One OK Rock'],
        description: "One of Japan's biggest rock festivals featuring international and domestic artists",
        imageUrl: 'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?q=80',  // Imagem real de festival
        isLive: false,
        type: EventType.festival,
        startTime: DateTime.now().add(const Duration(days: 29, hours: 23)),
        price: 150.00,
        occupancyPercentage: '70%',
        venue: 'Zozo Marine Stadium',
        address: '1 Mihama, Mihama Ward',
        city: 'Chiba',
        country: 'Japan',
        latitude: 35.6452,
        longitude: 140.0315,
      ),
      GlobalEvent(
        id: '2',
        title: 'Glastonbury Festival',
        artists: ['Arctic Monkeys', 'Worthy Farm', 'Pilton'],
        description: 'The largest greenfield festival in the world',
        imageUrl: 'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80',  // Imagem real de Glastonbury
        isLive: false,
        type: EventType.festival,
        startTime: DateTime.now().add(const Duration(days: 59, hours: 23)),
        price: 350.00,
        occupancyPercentage: '85%',
        venue: 'Worthy Farm',
        address: 'Worthy Ln, Pilton',
        city: 'Somerset',
        country: 'United Kingdom',
        latitude: 51.1788,
        longitude: -2.5790,
      ),
      GlobalEvent(
        id: '3',
        title: 'Coachella Valley Music and Arts Festival',
        artists: ['Bad Bunny', 'Empire P'],
        description: 'Annual music and arts festival in the Colorado Desert',
        imageUrl: 'https://images.unsplash.com/photo-1535086181678-5a5c4d23aa7d?q=80',  // Imagem real de Coachella
        isLive: false,
        type: EventType.festival,
        startTime: DateTime.now().add(const Duration(days: 89, hours: 23)),
        price: 450.00,
        occupancyPercentage: '90%',
        venue: 'Empire Polo Club',
        address: '81-800 Avenue 51',
        city: 'Indio',
        country: 'United States',
        latitude: 33.6823,
        longitude: -116.2383,
      ),
    ];
  }
} 