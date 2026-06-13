import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';
import 'models.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class UniApi {
  UniApi(this._supabase)
    : _dio = Dio(
        BaseOptions(
          baseUrl: Env.apiBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Content-Type': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _supabase.auth.currentSession?.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final SupabaseClient _supabase;
  final Dio _dio;

  dynamic _data(Response<dynamic> response) {
    final body = response.data as Map<String, dynamic>;
    if (body['ok'] == true) return body['data'];
    throw ApiException(body['error']?['message'] as String? ?? 'API error');
  }

  Never _handle(Object error) {
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map<String, dynamic>) {
        throw ApiException(
          body['error']?['message'] as String? ?? error.message ?? 'API error',
        );
      }
      throw ApiException(error.message ?? 'Network error');
    }
    throw ApiException(error.toString());
  }

  Future<Profile> me() async {
    try {
      return Profile.fromJson(
        _data(await _dio.get('/me')) as Map<String, dynamic>,
      );
    } catch (error) {
      _handle(error);
    }
  }

  Future<Paged<Course>> courses({String? q}) async {
    try {
      final response = await _dio.get(
        '/courses',
        queryParameters: {if (q != null && q.trim().isNotEmpty) 'q': q.trim()},
      );
      final body = response.data as Map<String, dynamic>;
      return Paged(
        items: (body['data'] as List<dynamic>)
            .map((item) => Course.fromJson(item as Map<String, dynamic>))
            .toList(),
        meta: PageMeta.fromJson(body['meta'] as Map<String, dynamic>?),
      );
    } catch (error) {
      _handle(error);
    }
  }

  Future<Course> saveCourse({
    Course? existing,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = existing == null
          ? await _dio.post('/courses', data: body)
          : await _dio.patch('/courses/${existing.id}', data: body);
      return Course.fromJson(_data(response) as Map<String, dynamic>);
    } catch (error) {
      _handle(error);
    }
  }

  Future<void> deleteCourse(String id) async {
    try {
      await _dio.delete('/courses/$id');
    } catch (error) {
      _handle(error);
    }
  }

  Future<Paged<Deadline>> deadlines({
    String? q,
    String? status,
    String? priority,
    String? courseId,
  }) async {
    try {
      final response = await _dio.get(
        '/deadlines',
        queryParameters: {
          'limit': 100,
          if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
          if (status != null && status != 'All') 'status': status,
          if (priority != null && priority != 'All') 'priority': priority,
          if (courseId != null && courseId != 'All') 'course_id': courseId,
        },
      );
      final body = response.data as Map<String, dynamic>;
      return Paged(
        items: (body['data'] as List<dynamic>)
            .map((item) => Deadline.fromJson(item as Map<String, dynamic>))
            .toList(),
        meta: PageMeta.fromJson(body['meta'] as Map<String, dynamic>?),
      );
    } catch (error) {
      _handle(error);
    }
  }

  Future<Deadline> saveDeadline({
    Deadline? existing,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = existing == null
          ? await _dio.post('/deadlines', data: body)
          : await _dio.patch('/deadlines/${existing.id}', data: body);
      return Deadline.fromJson(_data(response) as Map<String, dynamic>);
    } catch (error) {
      _handle(error);
    }
  }

  Future<void> deleteDeadline(String id) async {
    try {
      await _dio.delete('/deadlines/$id');
    } catch (error) {
      _handle(error);
    }
  }

  Future<void> setReminder(String deadlineId, List<int> offsets) async {
    try {
      await _dio.patch(
        '/deadlines/$deadlineId/reminder',
        data: {
          'enabled': offsets.isNotEmpty,
          if (offsets.isNotEmpty) 'reminder_offsets': offsets,
          'channel': 'in_app',
        },
      );
    } catch (error) {
      _handle(error);
    }
  }

  Future<WeeklyDashboard> weeklyDashboard() async {
    try {
      return WeeklyDashboard.fromJson(
        _data(await _dio.get('/dashboard/weekly')) as Map<String, dynamic>,
      );
    } catch (error) {
      _handle(error);
    }
  }

  Future<Paged<Reminder>> reminders() async {
    try {
      final response = await _dio.get(
        '/reminders',
        queryParameters: {'limit': 100},
      );
      final body = response.data as Map<String, dynamic>;
      return Paged(
        items: (body['data'] as List<dynamic>)
            .map((item) => Reminder.fromJson(item as Map<String, dynamic>))
            .toList(),
        meta: PageMeta.fromJson(body['meta'] as Map<String, dynamic>?),
      );
    } catch (error) {
      _handle(error);
    }
  }
}
