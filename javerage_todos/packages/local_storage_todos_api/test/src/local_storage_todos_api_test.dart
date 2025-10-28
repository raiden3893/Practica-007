import 'package:flutter_test/flutter_test.dart';
import 'package:local_storage_todos_api/local_storage_todos_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocalStorageTodosApi', () {
    late SharedPreferences plugin;

    setUp(() async {
      plugin = await SharedPreferences.getInstance();
      SharedPreferences.setMockInitialValues({});
    });

    test('can be instantiated', () {
      expect(LocalStorageTodosApi(plugin: plugin), isNotNull);
    });
  });
}
