import 'dart:io';

import 'package:dio/dio.dart';

Future<void> main() async {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://soundify.easyfound.ir/api/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  try {
    stdout.writeln('Fetching tracks...');

    final response = await dio.get<dynamic>(
      '/tracks',
      queryParameters: {'page': 1, 'page_size': 5},
    );

    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }

    stdout.writeln('HTTP status: ${response.statusCode}');
    stdout.writeln('Total tracks: ${data['count']}');

    final results = data['results'];

    if (results is List) {
      for (final item in results) {
        if (item is Map) {
          stdout.writeln('${item['title']} - ${item['artist']}');
        }
      }
    }

    stdout.writeln('\nFetching featured tracks...');

    final featuredResponse = await dio.get<dynamic>(
      '/tracks/featured',
      queryParameters: {'page': 1, 'page_size': 5},
    );

    final featuredData = featuredResponse.data;

    if (featuredData is Map) {
      final featuredResults = featuredData['results'];

      if (featuredResults is List) {
        stdout.writeln('Featured tracks: ${featuredResults.length}');
      }
    }

    stdout.writeln('\nAPI connection successful!');
  } on DioException catch (error) {
    stderr.writeln('Network error: ${error.message}');
    stderr.writeln('HTTP status: ${error.response?.statusCode}');

    exitCode = 1;
  } catch (error) {
    stderr.writeln('Error: $error');
    exitCode = 1;
  } finally {
    dio.close();
  }
}
