import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../posts/providers.dart';

class PostsListPage extends ConsumerStatefulWidget {
  const PostsListPage({super.key});

  @override
  ConsumerState<PostsListPage> createState() => _PostsListPageState();
}

class _PostsListPageState extends ConsumerState<PostsListPage> {
  @override
  Widget build(BuildContext context) {
    ref.listen(postsNotifierProvider, (previous, next) {
      if (next.hasError && !next.isLoading && mounted) {
        final message = next.error.toString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi tải danh sách: $message')),
        );
      }
    });
    final posts = ref.watch(postsNotifierProvider);
    final total = ref.watch(postsCountProvider);
    final example = ref.watch(exampleProvider);
    final isRefreshing =
        ref.watch(postsNotifierProvider.select((value) => value.isLoading));
    return Scaffold(
      appBar: AppBar(
        title: Text('Danh sách bài viết ($total)'),
        actions: [
          IconButton(
            onPressed: isRefreshing
                ? null
                : () => ref.read(postsNotifierProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới',
          ),
        ],
      ),
      body: posts.when(
        data: (s) {
          return Column(
            children: [
              const _SearchBar(),
              Expanded(child: _PostsListView()),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Lỗi tải dữ liệu: $err'),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/post/new'),
        icon: const Icon(Icons.add),
        label: const Text('Thêm mới'),
      ),
    );
  }
}

class _SearchBar extends HookConsumerWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = useTextEditingController();
    useListenable(ctrl);
    useEffect(() {
      void onChanged() {
        ref.read(searchQueryProvider.notifier).set(ctrl.text);
      }

      ctrl.addListener(onChanged);
      return () => ctrl.removeListener(onChanged);
    }, [ctrl]);

    final count = ref.watch(filteredPostsProvider).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm kiếm tiêu đề/nội dung...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('$count'),
        ],
      ),
    );
  }
}

class _PostsListView extends HookConsumerWidget {
  const _PostsListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = useScrollController();
    final isLoadingMore = ref.watch(
      postsNotifierProvider
          .select((value) => value.value?.isLoadingMore ?? false),
    );
    useEffect(() {
      void onScroll() {
        if (!ctrl.hasClients) return;
        final max = ctrl.position.maxScrollExtent;
        final offset = ctrl.offset;
        if (offset >= max - 120 && !isLoadingMore) {
          ref.read(postsNotifierProvider.notifier).loadNextPage();
        }
      }

      ctrl.addListener(onScroll);
      return () => ctrl.removeListener(onScroll);
    }, [ctrl, isLoadingMore]);

    final filtered = ref.watch(filteredPostsProvider);
    final s = ref.watch(postsNotifierProvider).value;

    return ListView.separated(
      controller: ctrl,
      itemCount: filtered.length + ((s?.hasMore ?? false) ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index >= filtered.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: (s?.isLoadingMore ?? false)
                  ? const CircularProgressIndicator()
                  : const Text('Kéo xuống để tải thêm'),
            ),
          );
        }
        final p = filtered[index];
        return ListTile(
          title: Text(p.title),
          subtitle: Text(
            p.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => context.push('/post/${p.id}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: p.id == null
                ? null
                : () async {
                    await ref
                        .read(postsNotifierProvider.notifier)
                        .remove(p.id!);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã xoá bài viết')),
                    );
                  },
          ),
        );
      },
    );
  }
}
