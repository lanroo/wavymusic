import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/event_post.dart';
import 'post_service_interface.dart';

class MockPostService implements PostServiceInterface {
  static final MockPostService _instance = MockPostService._internal();
  factory MockPostService() => _instance;
  MockPostService._internal();

  final Map<String, List<EventPost>> _eventPosts = {};
  final Map<String, Set<String>> _postLikes = {};
  final Map<String, List<String>> _postComments = {};

  @override
  Future<String> uploadImage(File imageFile) async {
    try {
      // Simula um delay de upload
      await Future.delayed(const Duration(seconds: 1));
      
      // Em produção, isso seria o upload para um serviço de storage (S3, Firebase, etc)
      // Por enquanto, retorna o path local como URL
      return imageFile.path;
    } catch (e) {
      debugPrint('Erro ao fazer upload da imagem: $e');
      throw Exception('Falha ao fazer upload da imagem');
    }
  }

  @override
  Future<List<String>> uploadImages(List<String> imagePaths) async {
    try {
      final uploadedUrls = <String>[];
      
      for (final path in imagePaths) {
        final url = await uploadImage(File(path));
        uploadedUrls.add(url);
      }

      return uploadedUrls;
    } catch (e) {
      debugPrint('Erro ao fazer upload das imagens: $e');
      throw Exception('Falha ao fazer upload das imagens');
    }
  }

  @override
  Future<void> createPost(EventPost post) async {
    try {
      // Simula um delay de criação
      await Future.delayed(const Duration(seconds: 1));
      
      // Adiciona o post à lista do evento
      if (!_eventPosts.containsKey(post.eventId)) {
        _eventPosts[post.eventId] = [];
      }
      _eventPosts[post.eventId]!.add(post);
      
      // Inicializa as estruturas de interação
      _postLikes[post.id] = {};
      _postComments[post.id] = [];

      debugPrint('Post criado com sucesso: ${post.content}');
    } catch (e) {
      debugPrint('Erro ao criar post: $e');
      throw Exception('Falha ao criar post');
    }
  }

  @override
  Future<List<EventPost>> getPostsForEvent(String eventId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      return _eventPosts[eventId] ?? EventPost.getMockPosts(eventId);
    } catch (e) {
      debugPrint('Erro ao buscar posts do evento: $e');
      throw Exception('Falha ao buscar posts do evento');
    }
  }

  @override
  Future<void> likePost(String postId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      if (!_postLikes.containsKey(postId)) {
        _postLikes[postId] = {};
      }
      
      // Em produção, isso seria o ID real do usuário
      const userId = 'current_user';
      _postLikes[postId]!.add(userId);
    } catch (e) {
      debugPrint('Erro ao curtir post: $e');
      throw Exception('Falha ao curtir post');
    }
  }

  @override
  Future<void> unlikePost(String postId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      if (_postLikes.containsKey(postId)) {
        const userId = 'current_user';
        _postLikes[postId]!.remove(userId);
      }
    } catch (e) {
      debugPrint('Erro ao descurtir post: $e');
      throw Exception('Falha ao descurtir post');
    }
  }

  @override
  Future<void> commentOnPost(String postId, String comment) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (!_postComments.containsKey(postId)) {
        _postComments[postId] = [];
      }
      
      _postComments[postId]!.add(comment);
    } catch (e) {
      debugPrint('Erro ao comentar no post: $e');
      throw Exception('Falha ao comentar no post');
    }
  }

  @override
  Future<void> deletePost(String postId) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Remove o post de todas as listas de eventos
      for (final posts in _eventPosts.values) {
        posts.removeWhere((post) => post.id == postId);
      }
      
      // Limpa as interações
      _postLikes.remove(postId);
      _postComments.remove(postId);
    } catch (e) {
      debugPrint('Erro ao deletar post: $e');
      throw Exception('Falha ao deletar post');
    }
  }

  @override
  Future<void> reportPost(String postId, String reason) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      debugPrint('Post $postId reportado. Motivo: $reason');
    } catch (e) {
      debugPrint('Erro ao reportar post: $e');
      throw Exception('Falha ao reportar post');
    }
  }
} 