import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LiveRepository {
  final SupabaseClient _supabase;

  LiveRepository({SupabaseClient? client})
      : _supabase = client ?? Supabase.instance.client;

  // Start a stream
  Future<String> startStream(String title) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not logged in');

    final response = await _supabase.from('streams').insert({
      'host_id': userId,
      'title': title,
      'status': 'live',
      'viewer_count': 0,
    }).select().single();

    return response['id'] as String;
  }

  // End a stream
  Future<void> endStream(String streamId) async {
    await _supabase.from('streams').update({
      'status': 'ended',
    }).eq('id', streamId);
  }

  // Stream of active streams (Realtime)
  Stream<List<Map<String, dynamic>>> get activeStreams {
    return _supabase
        .from('streams')
        .stream(primaryKey: ['id'])
        .eq('status', 'live')
        .order('created_at', ascending: false)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }
}

final liveRepositoryProvider = Provider<LiveRepository>((ref) {
  return LiveRepository();
});

final activeStreamsProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(liveRepositoryProvider).activeStreams;
});
