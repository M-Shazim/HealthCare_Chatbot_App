import 'package:hive/hive.dart';
import '../models/user_profile.dart';

class UserProfileService {
  static const String _boxName = 'user_profile';

  // Save profile to Hive
  Future<void> saveProfile(UserProfile profile) async {
    final box = await Hive.openBox<UserProfile>(_boxName);
    await box.put('profile', profile);
  }

  // Get profile from Hive (offline)
  Future<UserProfile?> getProfile() async {
    final box = await Hive.openBox<UserProfile>(_boxName);
    return box.get('profile');
  }

  // Clear profile
  Future<void> clearProfile() async {
    final box = await Hive.openBox<UserProfile>(_boxName);
    await box.delete('profile');
  }
}
