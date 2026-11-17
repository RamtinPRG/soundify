import 'dart:io';

import 'package:soundify/core/network/api_client.dart';
import 'package:soundify/core/network/api_exception.dart';

Future<void> main() async {
  final api = ApiClient();

  try {
    stdout.writeln('Connecting to Soundify API...');

    final response = await api.get('/tracks');

    stdout.writeln('HTTP status: ${response.statusCode}');

    stdout.writeln('Response type: ${response.data.runtimeType}');

    stdout.writeln('Connection successful!');
  } on ApiException catch (error) {
    stderr.writeln('API error: ${error.message}');
    stderr.writeln('Status code: ${error.statusCode}');
    exitCode = 1;
  } finally {
    api.close();
  }
}
