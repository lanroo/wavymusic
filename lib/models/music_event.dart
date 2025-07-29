import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class MusicEvent {
  final String id;
  final String title;
  final String description;
  final List<String> artists;
  final String venue;
  final String address;
  final LatLng location;
  final DateTime dateTime;
  final DateTime? endDateTime;
  final double? ticketPrice;
  final String? ticketUrl;
  final String? imageUrl;
  final List<String> genres;
  final EventType type;
  final EventStatus status;
  final int capacity;
  final int attendees;
  final double rating;
  final List<String> tags;

  MusicEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.artists,
    required this.venue,
    required this.address,
    required this.location,
    required this.dateTime,
    this.endDateTime,
    this.ticketPrice,
    this.ticketUrl,
    this.imageUrl,
    required this.genres,
    required this.type,
    required this.status,
    required this.capacity,
    required this.attendees,
    required this.rating,
    required this.tags,
  });

  // Getters úteis
  bool get isToday {
    final now = DateTime.now();
    return dateTime.year == now.year &&
           dateTime.month == now.month &&
           dateTime.day == now.day;
  }

  bool get isUpcoming {
    return dateTime.isAfter(DateTime.now());
  }

  bool get isLive {
    final now = DateTime.now();
    final end = endDateTime ?? dateTime.add(const Duration(hours: 3));
    return now.isAfter(dateTime) && now.isBefore(end);
  }

  String get formattedPrice {
    if (ticketPrice == null) return 'Gratuito';
    if (ticketPrice == 0) return 'Gratuito';
    return 'R\$ ${ticketPrice!.toStringAsFixed(2)}';
  }

  String get occupancyPercentage {
    if (capacity == 0) return '0%';
    return '${((attendees / capacity) * 100).round()}%';
  }

  Duration get timeUntilStart {
    return dateTime.difference(DateTime.now());
  }

  String get timeUntilStartFormatted {
    final duration = timeUntilStart;
    if (duration.isNegative) return 'Já começou';
    
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else {
      return '${duration.inMinutes}m';
    }
  }
}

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

enum EventStatus {
  scheduled,
  live,
  cancelled,
  postponed,
  soldOut,
  fewTicketsLeft,
}

extension EventTypeExtension on EventType {
  String get displayName {
    switch (this) {
      case EventType.concert:
        return 'Show';
      case EventType.festival:
        return 'Festival';
      case EventType.clubNight:
        return 'Balada';
      case EventType.openMic:
        return 'Open Mic';
      case EventType.listeningParty:
        return 'Listening Party';
      case EventType.releaseParty:
        return 'Lançamento';
      case EventType.acoustic:
        return 'Acústico';
      case EventType.djSet:
        return 'DJ Set';
      case EventType.karaoke:
        return 'Karaokê';
      case EventType.battle:
        return 'Battle';
      case EventType.workshop:
        return 'Workshop';
      case EventType.meetup:
        return 'Encontro';
    }
  }

  String get icon {
    switch (this) {
      case EventType.concert:
        return '🎤';
      case EventType.festival:
        return '🎪';
      case EventType.clubNight:
        return '🕺';
      case EventType.openMic:
        return '🎙️';
      case EventType.listeningParty:
        return '🎧';
      case EventType.releaseParty:
        return '🚀';
      case EventType.acoustic:
        return '🎸';
      case EventType.djSet:
        return '🎛️';
      case EventType.karaoke:
        return '🎵';
      case EventType.battle:
        return '⚔️';
      case EventType.workshop:
        return '📚';
      case EventType.meetup:
        return '👥';
    }
  }

  IconData get iconData {
    switch (this) {
      case EventType.concert:
        return Icons.mic;
      case EventType.festival:
        return Icons.festival;
      case EventType.clubNight:
        return Icons.nightlife;
      case EventType.openMic:
        return Icons.record_voice_over;
      case EventType.listeningParty:
        return Icons.headphones;
      case EventType.releaseParty:
        return Icons.launch;
      case EventType.acoustic:
        return Icons.music_note;
      case EventType.djSet:
        return Icons.equalizer;
      case EventType.karaoke:
        return Icons.piano;
      case EventType.battle:
        return Icons.sports_mma;
      case EventType.workshop:
        return Icons.school;
      case EventType.meetup:
        return Icons.group;
    }
  }
}

extension EventStatusExtension on EventStatus {
  String get displayName {
    switch (this) {
      case EventStatus.scheduled:
        return 'Agendado';
      case EventStatus.live:
        return 'Ao Vivo';
      case EventStatus.cancelled:
        return 'Cancelado';
      case EventStatus.postponed:
        return 'Adiado';
      case EventStatus.soldOut:
        return 'Esgotado';
      case EventStatus.fewTicketsLeft:
        return 'Últimos ingressos';
    }
  }

  bool get isActive {
    return this == EventStatus.scheduled || 
           this == EventStatus.live || 
           this == EventStatus.fewTicketsLeft;
  }
} 