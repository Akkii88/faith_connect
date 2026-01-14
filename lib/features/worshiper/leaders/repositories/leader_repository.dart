import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/leader_provider.dart'; // For LeaderData model
import '../../../../core/constants/assets.dart';
import '../../../auth/auth_repository.dart';

final leaderRepositoryProvider = Provider<LeaderRepository>((ref) {
  return LeaderRepository(Supabase.instance.client);
});

class LeaderRepository {
  final SupabaseClient _client;

  LeaderRepository(this._client);

  Future<List<LeaderData>> getLeaders() async {
    final userId = _client.auth.currentUser?.id;
    
    // 1. Fetch all users with role 'leader' (or 'religious leader' depending on what we saved)
    // We saved 'leader' in AuthRepository.
    final response = await _client
        .from('users')
        .select()
        .eq('role', 'leader')
        .order('created_at', ascending: false);
    
    final List<dynamic> data = response as List<dynamic>;

    // 2. Fetch my follows if logged in
    Set<String> followedLeaderIds = {};
    if (userId != null) {
      final followsResponse = await _client
          .from('follows')
          .select('leader_id')
          .eq('follower_id', userId);
      
      final List<dynamic> followsData = followsResponse as List<dynamic>;
      followedLeaderIds = followsData.map((e) => e['leader_id'] as String).toSet();
    }

    // 3. Map to LeaderData
    return data.map((json) {
      return LeaderData(
        id: json['id'] ?? '',
        name: json['username'] ?? 'Unknown Leader',
        faith: json['faith'] ?? 'Interfaith',
        avatarUrl: json['avatar_url'] ?? Assets.defaultAvatar,
        bio: json['bio'] ?? 'No bio available.',
        isFollowing: followedLeaderIds.contains(json['id']),
      );
    }).toList();
  }

  Future<void> followLeader(String leaderId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('Must be logged in to follow');

    await _client.from('follows').insert({
      'follower_id': userId,
      'leader_id': leaderId,
    });
  }

  Future<void> unfollowLeader(String leaderId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('Must be logged in to unfollow');

    await _client.from('follows').delete().match({
      'follower_id': userId,
      'leader_id': leaderId,
    });
  }
}
