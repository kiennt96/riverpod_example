import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../posts/providers.dart';

class PostDetailPage extends ConsumerWidget {
  final int id;

  const PostDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final post = ref.watch(postDetailProvider(id));
    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết #$id'),
        actions: [
          IconButton(
            onPressed: () => context.push('/post/$id/edit'),
            icon: const Icon(Icons.edit),
            tooltip: 'Sửa',
          ),
        ],
      ),
      body: post.when(
        data: (p) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(p.body),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Không tải được bài viết: $err'),
          ),
        ),
      ),
    );
  }
}
