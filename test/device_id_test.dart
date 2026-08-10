import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fizjoapp/core/device_id.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('generates a uuid on first launch and reuses it afterwards', () async {
    final first = await DeviceId.getOrCreate();
    expect(first, isNotEmpty);

    final second = await DeviceId.getOrCreate();
    expect(second, first);
  });

  test('keeps an id that is already stored', () async {
    SharedPreferences.setMockInitialValues({
      DeviceId.storageKey: 'existing-id',
    });
    expect(await DeviceId.getOrCreate(), 'existing-id');
  });

  test('clear makes the next call issue a new id', () async {
    final first = await DeviceId.getOrCreate();
    await DeviceId.clear();
    expect(await DeviceId.getOrCreate(), isNot(first));
  });
}
