import '../models/post.dart';
import 'post_service.dart';

class PostRepository {
  final PostService _service;
  PostRepository(this._service);

  final Map<int, List<Post>> _pageCache = {};
  DateTime? _lastFetchAt;
  final Duration _ttl = const Duration(minutes: 5);

  bool _isFresh() {
    final t = _lastFetchAt;
    if (t == null) return false;
    return DateTime.now().difference(t) < _ttl;
  }

  Future<List<Post>> getPostsPage({
    int page = 1,
    int limit = 10,
    bool forceRefresh = false,
  }) async {
    final cached = _pageCache[page];
    if (!forceRefresh && cached != null && _isFresh()) {
      return cached;
    }
    final items = await _service.fetchPosts(page: page, limit: limit);
    _pageCache[page] = items;
    _lastFetchAt = DateTime.now();
    return items;
  }

  Future<Post> getPost(int id) => _service.fetchPost(id);

  Future<Post> create(Post input) async {
    final created = await _service.createPost(input);
    _pageCache.clear();
    _lastFetchAt = null;
    return created;
  }

  Future<Post> update(int id, Post input) async {
    final updated = await _service.updatePost(id, input);
    _pageCache.clear();
    _lastFetchAt = null;
    return updated;
  }

  Future<void> delete(int id) async {
    await _service.deletePost(id);
    _pageCache.clear();
    _lastFetchAt = null;
  }
}
