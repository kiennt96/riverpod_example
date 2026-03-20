import 'package:dio/dio.dart';
import '../models/post.dart';

class PostService {
  final Dio _dio;
  PostService(this._dio);

  Future<List<Post>> fetchPosts({int page = 1, int limit = 10}) async {
    final res = await _dio.get(
      '/posts',
      queryParameters: {
        '_page': page,
        '_limit': limit,
      },
    );
    final data = res.data as List<dynamic>;
    return data.map((e) => Post.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Post> fetchPost(int id) async {
    final res = await _dio.get('/posts/$id');
    return Post.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Post> createPost(Post input) async {
    final res = await _dio.post('/posts', data: input.toJson());
    return Post.fromJson(res.data as Map<String, dynamic>);
  }

  Future<Post> updatePost(int id, Post input) async {
    final res = await _dio.put('/posts/$id', data: input.toJson());
    return Post.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> deletePost(int id) async {
    await _dio.delete('/posts/$id');
  }
}
