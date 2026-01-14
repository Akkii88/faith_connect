import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/assets.dart';
import '../repositories/leader_repository.dart';

class LeaderData {
  final String id;
  final String name;
  final String faith;
  final String avatarUrl;
  final String bio;
  final bool isFollowing;

  LeaderData({
    required this.id,
    required this.name,
    required this.faith,
    required this.avatarUrl,
    required this.bio,
    this.isFollowing = false,
  });

  LeaderData copyWith({bool? isFollowing}) {
    return LeaderData(
      id: id,
      name: name,
      faith: faith,
      avatarUrl: avatarUrl,
      bio: bio,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

class LeadersNotifier extends AsyncNotifier<List<LeaderData>> {
  @override
  Future<List<LeaderData>> build() async {
    return ref.read(leaderRepositoryProvider).getLeaders();
  }

  Future<void> toggleFollow(String leaderId) async {
    final currentState = state.asData?.value;
    if (currentState == null) return;

    // Optimistic Update
    final index = currentState.indexWhere((l) => l.id == leaderId);
    if (index == -1) return;
    
    final leader = currentState[index];
    final isFollowing = leader.isFollowing;
    
    // Update State Optimistically
    state = AsyncData([
      for (final l in currentState)
        if (l.id == leaderId) l.copyWith(isFollowing: !isFollowing) else l,
    ]);

    try {
      if (isFollowing) {
        await ref.read(leaderRepositoryProvider).unfollowLeader(leaderId);
      } else {
        await ref.read(leaderRepositoryProvider).followLeader(leaderId);
      }
      // Assuming success, no need to rollback unless error
    } catch (e) {
      // Rollback on error
      state = AsyncData(currentState); // Revert
      // Ideally show error toast
    }
  }
}

final leadersProvider = AsyncNotifierProvider<LeadersNotifier, List<LeaderData>>(() {
  return LeadersNotifier();
});
