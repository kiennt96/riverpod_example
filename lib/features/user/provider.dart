import 'package:river/features/user/models/user.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'provider.g.dart';

@riverpod
User user(Ref ref) => User()
  ..firstName = 'John'
  ..lastName = 'Doe';
