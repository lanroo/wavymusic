import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/global_event.dart';
import '../../models/event_post.dart';
import '../../theme/colors.dart';
import 'create_post_screen.dart';

class EventDetailsScreen extends StatefulWidget {
  final GlobalEvent event;

  const EventDetailsScreen({
    super.key,
    required this.event,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  late List<EventPost> _posts;
  bool _showFloatingHeader = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _posts = EventPost.getMockPosts(widget.event.id);
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.offset > 200 && !_showFloatingHeader) {
      setState(() => _showFloatingHeader = true);
    } else if (_scrollController.offset <= 200 && _showFloatingHeader) {
      setState(() => _showFloatingHeader = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Conteúdo principal
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Header com imagem
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Imagem do evento
                      Image.network(
                        widget.event.imageUrl,
                        fit: BoxFit.cover,
                      ),
                      // Gradiente
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(204), // 0.8 * 255 = 204
                            ],
                          ),
                        ),
                      ),
                      // Informações do evento
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Badge do tipo de evento
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: _getEventColor(widget.event),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                widget.event.type.displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Título do evento
                            Text(
                              widget.event.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Artistas
                            Text(
                              widget.event.artists.join(" • "),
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

              // Feed de posts
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Seção de estatísticas
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatItem(
                            icon: Icons.people,
                            value: widget.event.occupancyPercentage,
                            label: 'Ocupação',
                          ),
                          _buildStatItem(
                            icon: Icons.calendar_today,
                            value: widget.event.formattedDateTime,
                            label: 'Data',
                          ),
                          _buildStatItem(
                            icon: Icons.chat_bubble,
                            value: '${_posts.length}',
                            label: 'Posts',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Lista de posts
                      ..._posts.map((post) => _buildPostCard(post)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Floating header (aparece ao rolar)
          if (_showFloatingHeader)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.black.withAlpha(204), // 0.8 * 255 = 204
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 16,
                  bottom: 16,
                  left: 16,
                  right: 16,
                ),
                child: Text(
                  widget.event.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ).animate().fadeIn(),
            ),
        ],
      ),
      // Botão de criar post
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CreatePostScreen(event: widget.event),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_comment),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildPostCard(EventPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(13), // 0.05 * 255 = 13
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withAlpha(26), // 0.1 * 255 = 26
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header do post
          Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 20,
                backgroundImage: post.userAvatar != null
                    ? NetworkImage(post.userAvatar!)
                    : null,
                child: post.userAvatar == null
                    ? Text(post.userName[0], style: const TextStyle(color: Colors.white))
                    : null,
              ),
              const SizedBox(width: 12),
              // Info do usuário
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          post.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (post.isVerified) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.verified,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      post.timeAgo,
                      style: TextStyle(
                        color: Colors.white.withAlpha(128), // 0.5 * 255 = 128
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Mood do post
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: post.moodColor.withAlpha(51), // 0.2 * 255 = 51
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  post.moodIcon,
                  color: post.moodColor,
                  size: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Conteúdo do post
          Text(
            post.content,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
          if (post.images.isNotEmpty) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                post.images[0],
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 12),
          // Hashtags
          Text(
            post.formattedHashtags,
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          // Ações do post
          Row(
            children: [
              _buildPostAction(
                icon: Icons.favorite_border,
                count: post.likes,
                onTap: () {},
              ),
              const SizedBox(width: 16),
              _buildPostAction(
                icon: Icons.chat_bubble_outline,
                count: post.comments,
                onTap: () {},
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white70),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPostAction({
    required IconData icon,
    required int count,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 20),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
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
      default:
        return Colors.blue;
    }
  }
} 