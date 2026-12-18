import 'package:core/errors.dart';
import 'package:data_supabase/post.dart';
import 'package:domain/post.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/post/presentation/providers/post_providers.dart';
import 'supabase_providers.dart';

part 'realtime_providers.g.dart';

@Riverpod(keepAlive: true)
RealtimeRemoteDataSource realtimeRemoteDataSource(Ref ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final datasource = SupabaseRealtimeRemoteDataSource(supabaseClient: supabase);

  ref.onDispose(datasource.dispose);

  if (supabase.auth.currentSession != null) {
    datasource.connect();
  }

  return datasource;
}

@riverpod
RealtimeRepository realtimeRepository(Ref ref) {
  return RealtimeRepositoryImpl(
    realtimeRemoteDataSource: ref.watch(realtimeRemoteDataSourceProvider),
    postRemoteDataSource: ref.watch(postRemoteDataSourceProvider),
  );
}

@riverpod
Stream<Either<Failure, PostDisplay>> realtimeNewPostStream(Ref ref) {
  return ref.watch(realtimeRepositoryProvider).newPostStream;
}
