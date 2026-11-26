import 'package:flutter_test/flutter_test.dart';
import 'package:foundation/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('SharedPreferencesJsonStorage stores and reads JSON collections', () async {
    final storage = await SharedPreferencesJsonStorage.create();

    expect(await storage.readCollection('characters'), isEmpty);

    await storage.writeCollection('characters', <Map<String, Object?>>[
      <String, Object?>{'id': 'c1', 'name': 'Mentor'},
    ]);

    final rows = await storage.readCollection('characters');
    expect(rows.single['id'], 'c1');
    expect(rows.single['name'], 'Mentor');
  });

  test('SharedPreferencesJsonStorage stores settings as JSON objects', () async {
    final storage = await SharedPreferencesJsonStorage.create();

    await storage.writeSetting('adapter_mode', <String, Object?>{'mode': 'remote'});
    final setting = await storage.readSetting('adapter_mode');
    expect(setting?['mode'], 'remote');

    expect(await storage.readSetting('missing'), isNull);
  });

  test('corrupt JSON degrades to empty values instead of crashing', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('foundation.collection.broken', 'not-json');
    await preferences.setString('foundation.setting.broken', '[]');
    final storage = SharedPreferencesJsonStorage(preferences);

    expect(await storage.readCollection('broken'), isEmpty);
    expect(await storage.readSetting('broken'), isNull);
  });
}
