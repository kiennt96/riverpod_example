import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../posts/models/post.dart';
import '../../posts/providers.dart';

class PostEditPage extends ConsumerStatefulWidget {
  final int? id;
  const PostEditPage({super.key, this.id});

  @override
  ConsumerState<PostEditPage> createState() => _PostEditPageState();
}

class _PostEditPageState extends ConsumerState<PostEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final id = widget.id;
    if (id != null) {
      Future.microtask(() async {
        final data = await ref.read(postDetailProvider(id).future);
        _titleCtrl.text = data.title;
        _bodyCtrl.text = data.body;
      });
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.id != null;
    final saving = ref.watch(postsNotifierProvider).isLoading;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Sửa bài viết' : 'Thêm bài viết'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nhập tiêu đề' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bodyCtrl,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Nội dung',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nhập nội dung' : null,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: saving
                  ? null
                  : () async {
                      if (!_formKey.currentState!.validate()) return;
                      final notifier =
                          ref.read(postsNotifierProvider.notifier);
                      if (isEdit) {
                        await notifier.updatePost(
                          widget.id!,
                          Post(
                            id: widget.id!,
                            title: _titleCtrl.text.trim(),
                            body: _bodyCtrl.text.trim(),
                            userId: 1,
                          ),
                        );
                      } else {
                        await notifier.add(
                          Post(
                            title: _titleCtrl.text.trim(),
                            body: _bodyCtrl.text.trim(),
                            userId: 1,
                          ),
                        );
                      }
                      if (context.mounted) {
                        context.pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isEdit
                                ? 'Đã cập nhật bài viết'
                                : 'Đã tạo bài viết'),
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.save),
              label: Text(saving ? 'Đang lưu...' : 'Lưu'),
            ),
          ],
        ),
      ),
    );
  }
}

