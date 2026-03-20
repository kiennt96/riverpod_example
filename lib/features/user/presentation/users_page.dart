import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:river/features/posts/providers.dart';
import 'package:river/features/user/provider.dart';

class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(userProvider.select((it) => it.firstName));
    final test = ref.watch(postsNotifierProvider.selectAsync((it) => it.items));
    ref.refresh(postsNotifierProvider.notifier);
    return Text('Hello $name');
  }
}
