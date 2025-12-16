import 'package:acoustics/core/constants/constants.dart';
import 'package:dio/dio.dart';
import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/core/storage/secure_storage_service.dart';
import 'package:acoustics/feature/auth/data/datasources/auth_remote_data_source.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_event.dart';

Dio createDioClient() {
  final dio = Dio(
    BaseOptions(
      baseUrl: '${apiUrl}api',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
  ));

  dio.interceptors
      .add(QueuedInterceptorsWrapper(onRequest: (options, handler) async {
    final storage = getIt<SecureStorageService>();
    final token = await storage.read('access_token');
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }, onError: (DioException e, handler) async {
    final status = e.response?.statusCode;
    final storage = getIt<SecureStorageService>();
    final isRefreshRequest = e.requestOptions.path.contains('/auth/refresh');

    if (status == 401 && !isRefreshRequest) {
      final refreshToken = await storage.read('refresh_token');

      if (refreshToken != null) {
        try {
          final newToken =
              await getIt<AuthRemoteDataSource>().refreshToken(refreshToken);

          await storage.write('access_token', newToken.accessToken);

          final cloneRequest = await dio.request(
            e.requestOptions.path,
            data: e.requestOptions.data,
            queryParameters: e.requestOptions.queryParameters,
            options: Options(
              method: e.requestOptions.method,
              headers: {
                ...e.requestOptions.headers,
                'Authorization': 'Bearer ${newToken.accessToken}',
              },
            ),
          );

          return handler.resolve(cloneRequest);
        } catch (e) {
          await storage.clear();
          Future.microtask(() => getIt<AuthBloc>().add(LogOut()));

          getIt<AuthBloc>().add(LogOut());
          return;
        }
      }

      await storage.clear();
      getIt<AuthBloc>().add(LogOut());
      return;
    }
    final responseData = e.response?.data;
    String errorMessage;

    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('error')) {
      errorMessage = responseData['error'] ?? 'Произошла ошибка';
    } else {
      errorMessage = switch (status) {
        400 => 'Некорректный запрос',
        403 => 'Доступ запрещён',
        404 => 'Ресурс не найден',
        500 => 'Ошибка сервера',
        _ => 'Произошла неизвестная ошибка',
      };
    }

    return handler.next(
      DioException(
        requestOptions: e.requestOptions,
        response: e.response,
        type: e.type,
        error: errorMessage,
        message: errorMessage,
      ),
    );
  }));

  return dio;
}
