// import 'package:dio/dio.dart';
// import '../../constants.dart';
// import 'local_storage.dart';
//
// class DioClient {
//   late Dio dio;
//
//   DioClient() {
//     dio = Dio(
//       BaseOptions(
//         baseUrl: .baseUrl,
//         connectTimeout: const Duration(seconds: 10),
//         receiveTimeout: const Duration(seconds: 10),
//         contentType: "application/json",
//       ),
//     );
//
//
//     dio.interceptors.add(_AuthInterceptor());
//     dio.interceptors.add(LogInterceptor(
//       requestBody: true,
//       responseBody: true,
//       request: true,
//       requestHeader: true,
//     ));
//   }
//
//
//   Future<Response> get(
//       String path, {
//         Map<String, dynamic>? query,
//       }) async {
//     try {
//       return await dio.get(path, queryParameters: query);
//     } catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   Future<Response> post(
//       String path, {
//         dynamic data,
//       }) async {
//     try {
//       return await dio.post(path, data: data);
//     } catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   Future<Response> put(
//       String path, {
//         dynamic data,
//       }) async {
//     try {
//       return await dio.put(path, data: data);
//     } catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//   Future<Response> delete(String path) async {
//     try {
//       return await dio.delete(path);
//     } catch (e) {
//       throw _handleError(e);
//     }
//   }
//
//
//   DioException _handleError(Object e) {
//     if (e is DioException) {
//       return e;
//     } else {
//       return DioException(
//         requestOptions: RequestOptions(),
//         type: DioExceptionType.unknown,
//         error: e.toString(),
//       );
//     }
//   }
// }
//
// class _AuthInterceptor extends Interceptor {
//   final LocalStorage _localStorage = LocalStorage();
//
//   @override
//   void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
//     try {
//       final token = await _localStorage.getToken();
//
//       if (token != null && token.isNotEmpty) {
//         options.headers["Authorization"] = "Bearer $token";
//       }
//     } catch (e) {
//       print("Error reading token: $e");
//     }
//
//     return handler.next(options);
//   }
//
//   @override
//   void onError(DioException err, ErrorInterceptorHandler handler) async {
//     if (err.response?.statusCode == 401) {
//       print(" 401 Unauthorized – Token hết hạn hoặc không hợp lệ.");
//
//     }
//
//     return handler.next(err);
//   }
// }
