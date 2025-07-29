import 'dart:io';
import '../models/event_post.dart';

abstract class PostServiceInterface {
  Future<String> uploadImage(File imageFile);
  Future<List<String>> uploadImages(List<String> imagePaths);
  Future<void> createPost(EventPost post);
  Future<List<EventPost>> getPostsForEvent(String eventId);
  Future<void> likePost(String postId);
  Future<void> unlikePost(String postId);
  Future<void> commentOnPost(String postId, String comment);
  Future<void> deletePost(String postId);
  Future<void> reportPost(String postId, String reason);
} 