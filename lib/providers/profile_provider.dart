import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profile_model.dart';
import '../services/profile_service.dart';

final profileServiceProvider = Provider<ProfileService>((ref) => ProfileService());

final profileProvider =
    FutureProvider.family<ProfileModel?, String>((ref, userId) async {
  final data = await ref.read(profileServiceProvider).getProfile(userId);
  if (data == null) return null;
  return ProfileModel.fromJson(data);
});
