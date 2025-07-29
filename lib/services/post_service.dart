import 'dart:io';
import '../models/event_post.dart';
import 'post_service_interface.dart';
import 'mock_post_service.dart';

/// Serviço para gerenciar posts e interações sociais.
/// 
/// Em desenvolvimento, usa uma implementação mock que simula as operações.
/// Em produção, será substituído por uma implementação que se comunica com o backend.
class PostService implements PostServiceInterface {
  static final PostService _instance = PostService._internal();
  factory PostService() => _instance;
  PostService._internal();

  // Em desenvolvimento, usa a implementação mock
  final PostServiceInterface _implementation = MockPostService();

  // Em produção, isso será substituído por algo como:
  // final PostServiceInterface _implementation = ApiPostService(
  //   baseUrl: 'https://api.wavy.com',
  //   apiKey: 'seu_api_key',
  // );

  @override
  Future<String> uploadImage(File imageFile) {
    return _implementation.uploadImage(imageFile);
  }

  @override
  Future<List<String>> uploadImages(List<String> imagePaths) {
    return _implementation.uploadImages(imagePaths);
  }

  @override
  Future<void> createPost(EventPost post) {
    return _implementation.createPost(post);
  }

  @override
  Future<List<EventPost>> getPostsForEvent(String eventId) {
    return _implementation.getPostsForEvent(eventId);
  }

  @override
  Future<void> likePost(String postId) {
    return _implementation.likePost(postId);
  }

  @override
  Future<void> unlikePost(String postId) {
    return _implementation.unlikePost(postId);
  }

  @override
  Future<void> commentOnPost(String postId, String comment) {
    return _implementation.commentOnPost(postId, comment);
  }

  @override
  Future<void> deletePost(String postId) {
    return _implementation.deletePost(postId);
  }

  @override
  Future<void> reportPost(String postId, String reason) {
    return _implementation.reportPost(postId, reason);
  }
} 