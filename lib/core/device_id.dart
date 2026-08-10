import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Persistent identifier of this app installation.
///
/// The id is generated once, on the first launch after install, and kept in
/// [SharedPreferences]. It survives app restarts and updates, and is gone when
/// the app is uninstalled — a reinstall gets a fresh id.
class DeviceId {
  const DeviceId._();

  static const storageKey = 'device_uuid';

  /// Returns the stored installation id, generating and persisting one on the
  /// first call after install.
  static Future<String> getOrCreate() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(storageKey);
    if (stored != null && stored.isNotEmpty) return stored;

    final id = const Uuid().v4();
    await prefs.setString(storageKey, id);
    return id;
  }

  /// Drops the stored id so the next [getOrCreate] issues a new one.
  /// Useful when the user logs out of the device for good, and in tests.
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(storageKey);
  }
}
