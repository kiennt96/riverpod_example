import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/posts/presentation/detail_page.dart';
import '../features/posts/presentation/edit_page.dart';
import '../features/posts/presentation/list_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'posts',
        builder: (context, state) => const PostsListPage(),
        routes: [
          GoRoute(
            path: 'post/new',
            name: 'post_new',
            builder: (context, state) => const PostEditPage(),
          ),
          GoRoute(
            path: 'post/:id',
            name: 'post_detail',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return PostDetailPage(id: id);
            },
            routes: [
              GoRoute(
                path: 'edit',
                name: 'post_edit',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  return PostEditPage(id: id);
                },
              ),
            ],
          ),
        ],
      ),
    ],
    navigatorKey: GlobalKey<NavigatorState>(),
  );
});
