import 'dart:convert';
import 'dart:io';

List<int> payload(
  String site,
  String name,
  String path, [
  Map<String, String> props = const {},
]) {
  if (site.trim().isEmpty ||
      name.trim().isEmpty ||
      utf8.encode(name).length > 80 ||
      RegExp(r'[\x00-\x1f\x7f-\x9f]').hasMatch(name + path) ||
      !path.startsWith('/') ||
      path.contains(RegExp(r'[?#]')) ||
      utf8.encode(path).length > 1024 ||
      utf8.encode(jsonEncode(props)).length > 2048) {
    throw ArgumentError('Invalid event');
  }
  final body = utf8.encode(
    jsonEncode({
      'site': site,
      'events': [
        {'name': name, 'path': path, 'props': props},
      ],
    }),
  );
  if (body.length > 32768) throw ArgumentError('Batch too large');
  return body;
}

Future<int> send(
  String endpoint,
  String site,
  String name,
  String path, [
  Map<String, String> props = const {},
]) async {
  final url = Uri.parse(endpoint);
  if (url.scheme != 'https' ||
      url.host.isEmpty ||
      url.userInfo.isNotEmpty ||
      url.hasQuery ||
      url.hasFragment) {
    throw ArgumentError('Invalid endpoint');
  }
  final body = payload(site, name, path, props);
  const timeout = Duration(seconds: 10);
  final client = HttpClient()..userAgent = 'WatchdogDart/1';
  try {
    final request = await client.postUrl(url).timeout(timeout);
    request.followRedirects = false;
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'text/plain;charset=UTF-8',
    );
    request.contentLength = body.length;
    request.add(body);
    final response = await request.close().timeout(timeout);
    return response.statusCode;
  } finally {
    client.close(force: true);
  }
}
