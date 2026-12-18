import 'dart:convert';
import 'watchdog.dart';

void main() {
  final data = jsonDecode(
    utf8.decode(payload('wd_demo', 'Buy', '/shop', {'size': 'S'})),
  );
  if (data['site'] != 'wd_demo' ||
      data['events'].single['props']['size'] != 'S') {
    throw StateError('Bad payload');
  }
  for (final name in ['  ', 'é' * 41]) {
    try {
      payload('wd_demo', name, '/');
      throw StateError('Invalid name accepted');
    } on ArgumentError {
      continue;
    }
  }
}
