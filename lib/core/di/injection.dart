import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import '../../features/posts/data/post_service.dart';
import '../../features/posts/data/post_repository.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  sl.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: 'https://jsonplaceholder.typicode.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      ),
    );
    return dio;
  });

  sl.registerLazySingleton<PostService>(() => PostService(sl<Dio>()));

  sl.registerLazySingleton<PostRepository>(
    () => PostRepository(sl<PostService>()),
  );
}
