import 'package:flutter/material.dart';

enum PostType {
  excitement,    // Expectativa para o evento
  review,        // Avaliação/review
  photo,         // Compartilhamento de foto
  video,         // Compartilhamento de vídeo
  question,      // Pergunta sobre o evento
  update,        // Atualização sobre o evento
  memory,        // Memória de edição anterior
  ticketSale,    // Venda de ingresso
  ticketTransfer, // Repasse de ingresso
}

enum PostMood {
  excited,       // Super animado
  happy,         // Feliz
  neutral,       // Neutro
  disappointed,  // Decepcionado
  angry,         // Irritado
}

class TicketInfo {
  final String sector;          // Setor do ingresso
  final String type;            // Tipo (meia, inteira, etc)
  final double originalPrice;   // Preço original
  final double askingPrice;     // Preço pedido
  final int quantity;           // Quantidade disponível
  final bool isTransfer;        // Se é repasse (true) ou venda (false)
  final String? proofImageUrl;  // URL da imagem do comprovante

  const TicketInfo({
    required this.sector,
    required this.type,
    required this.originalPrice,
    required this.askingPrice,
    required this.quantity,
    this.isTransfer = false,
    this.proofImageUrl,
  });

  // Formata o preço com símbolo da moeda
  String get formattedPrice => 'R\$ ${askingPrice.toStringAsFixed(2)}';
  
  // Calcula o desconto em relação ao preço original
  double get discountPercentage {
    if (originalPrice <= 0) return 0;
    return ((originalPrice - askingPrice) / originalPrice * 100).clamp(0, 100);
  }

  // Retorna uma string formatada com o desconto
  String get formattedDiscount {
    final discount = discountPercentage;
    if (discount <= 0) return '';
    return '${discount.toStringAsFixed(0)}% OFF';
  }
}

extension PostMoodExtension on PostMood {
  Color get moodColor {
    switch (this) {
      case PostMood.excited:
        return Colors.purple;
      case PostMood.happy:
        return Colors.green;
      case PostMood.neutral:
        return Colors.blue;
      case PostMood.disappointed:
        return Colors.orange;
      case PostMood.angry:
        return Colors.red;
    }
  }

  IconData get moodIcon {
    switch (this) {
      case PostMood.excited:
        return Icons.mood;
      case PostMood.happy:
        return Icons.sentiment_very_satisfied;
      case PostMood.neutral:
        return Icons.sentiment_neutral;
      case PostMood.disappointed:
        return Icons.sentiment_dissatisfied;
      case PostMood.angry:
        return Icons.mood_bad;
    }
  }
}

class EventPost {
  final String id;
  final String eventId;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String content;
  final DateTime timestamp;
  final List<String> images;
  final PostType type;
  final List<String> hashtags;
  final int likes;
  final int comments;
  final bool isVerified;
  final PostMood mood;
  final TicketInfo? ticketInfo;  // Informações do ingresso (se for post de venda/repasse)

  EventPost({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.content,
    required this.timestamp,
    this.images = const [],
    required this.type,
    this.hashtags = const [],
    this.likes = 0,
    this.comments = 0,
    this.isVerified = false,
    required this.mood,
    this.ticketInfo,
  }) : assert(
         (type != PostType.ticketSale && type != PostType.ticketTransfer) || ticketInfo != null,
         'Posts de venda ou repasse de ingressos precisam incluir informações do ingresso',
       );

  String get formattedHashtags => hashtags.map((tag) => '#$tag').join(' ');

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return 'há ${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return 'há ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'há ${difference.inMinutes}min';
    } else {
      return 'agora';
    }
  }

  IconData get moodIcon => mood.moodIcon;
  Color get moodColor => mood.moodColor;

  // Mock data para testes
  static List<EventPost> getMockPosts(String eventId) {
    return [
      EventPost(
        id: '1',
        eventId: eventId,
        userId: 'user1',
        userName: 'Maria Silva',
        userAvatar: 'https://randomuser.me/api/portraits/women/1.jpg',
        content: 'Mal posso esperar para ver Foo Fighters! 🎸 Alguém mais vai estar lá? #SummerSonic #FooFighters',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        type: PostType.excitement,
        hashtags: ['SummerSonic2024', 'FooFighters', 'Rock'],
        likes: 45,
        comments: 12,
        mood: PostMood.excited,
      ),
      EventPost(
        id: '2',
        eventId: eventId,
        userId: 'official',
        userName: 'Summer Sonic Official',
        userAvatar: 'https://example.com/summersonic.jpg',
        content: 'Últimos preparativos para receber vocês! Palco principal está ficando incrível! 🎪✨',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        images: ['https://example.com/stage.jpg'],
        type: PostType.update,
        hashtags: ['SummerSonic2024', 'Backstage'],
        likes: 230,
        comments: 45,
        isVerified: true,
        mood: PostMood.excited,
      ),
      EventPost(
        id: '3',
        eventId: eventId,
        userId: 'user2',
        userName: 'João Santos',
        content: 'Vendo 2 ingressos para o setor VIP! Comprei mas não vou poder ir 😢',
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        type: PostType.ticketSale,
        hashtags: ['SummerSonic2024', 'Ingressos', 'VendaSegura'],
        likes: 15,
        comments: 8,
        mood: PostMood.disappointed,
        ticketInfo: TicketInfo(
          sector: 'VIP',
          type: 'Inteira',
          originalPrice: 850.00,
          askingPrice: 750.00,
          quantity: 2,
          proofImageUrl: 'https://example.com/ticket_proof.jpg',
        ),
      ),
    ];
  }
} 