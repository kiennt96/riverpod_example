import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/di/injection.dart';
import '../user/models/user.dart';
import 'data/post_repository.dart';
import 'models/post.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
int postsPageSize(Ref ref) {
  return 10;
}

@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';

  void set(String value) => state = value;

  void clear() => state = '';
}

@riverpod
PostRepository postRepository(Ref ref) {
  return sl<PostRepository>();
}

@riverpod
Future<Post> postDetail(Ref ref, int id) async {
  final repo = ref.watch(postRepositoryProvider);
  return repo.getPost(id);
}

@riverpod
List<Post> filteredPosts(Ref ref) {
  final query = ref.watch(searchQueryProvider);
  final asyncState = ref.watch(postsNotifierProvider);
  final items = asyncState.value?.items ?? const <Post>[];
  if (query.isEmpty) return items;
  final q = query.toLowerCase();
  return items
      .where((p) =>
          (p.title.toLowerCase().contains(q)) ||
          (p.body.toLowerCase().contains(q)))
      .toList();
}

class PostsState {
  final List<Post> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;

  const PostsState({
    required this.items,
    required this.page,
    required this.hasMore,
    required this.isLoadingMore,
  });

  PostsState copyWith({
    List<Post>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return PostsState(
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

@riverpod
class PostsNotifier extends _$PostsNotifier {
  @override
  Future<PostsState> build() async {
    final repo = ref.read(postRepositoryProvider);
    final limit = ref.read(postsPageSizeProvider);
    final firstPage = await repo.getPostsPage(page: 1, limit: limit);
    final hasMore = firstPage.length == limit;
    return PostsState(
      items: firstPage,
      page: 1,
      hasMore: hasMore,
      isLoadingMore: false,
    );
  }

  Future<void> refresh() async {
    final repo = ref.read(postRepositoryProvider);
    state = const AsyncLoading();
    final value = await AsyncValue.guard(() async {
      final limit = ref.read(postsPageSizeProvider);
      final firstPage =
          await repo.getPostsPage(page: 1, limit: limit, forceRefresh: true);
      final hasMore = firstPage.length == limit;
      return PostsState(
        items: firstPage,
        page: 1,
        hasMore: hasMore,
        isLoadingMore: false,
      );
    });
    state = value;
  }

  Future<void> loadNextPage() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) {
      return;
    }
    state = AsyncValue.data(current.copyWith(isLoadingMore: true));
    final repo = ref.read(postRepositoryProvider);
    final limit = ref.read(postsPageSizeProvider);
    final nextPage = current.page + 1;
    final items = await repo.getPostsPage(page: nextPage, limit: limit);
    final hasMore = items.length == limit;
    final merged = [...current.items, ...items];
    state = AsyncValue.data(
      current.copyWith(
        items: merged,
        page: nextPage,
        hasMore: hasMore,
        isLoadingMore: false,
      ),
    );
  }

  Future<void> add(Post input) async {
    final repo = ref.read(postRepositoryProvider);
    final created = await repo.create(input);
    final current = state.value;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(items: [created, ...current.items]),
    );
  }

  Future<void> updatePost(int id, Post input) async {
    final repo = ref.read(postRepositoryProvider);
    final updated = await repo.update(id, input);
    final current = state.value;
    if (current == null) return;
    final next = current.items.map((p) => p.id == id ? updated : p).toList();
    state = AsyncValue.data(current.copyWith(items: next));
  }

  Future<void> remove(int id) async {
    final repo = ref.read(postRepositoryProvider);
    await repo.delete(id);
    final current = state.value;
    if (current == null) return;
    final next = current.items.where((p) => p.id != id).toList();
    state = AsyncValue.data(current.copyWith(items: next));
  }
}

@riverpod
int postsCount(Ref ref) {
  final asyncState = ref.watch(postsNotifierProvider);
  return asyncState.value?.items.length ?? 0;
}

@riverpod
class Example extends _$Example {
  @override
  Future<String> build() async {
    return 'example';
  }
}
