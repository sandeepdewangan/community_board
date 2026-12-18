import 'package:data_supabase/search.dart';
import 'package:domain/search.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/supabase_providers.dart';

part 'search_providers.g.dart';

//---------------------------------------------------------------------
// Data sources / repositories (DI only)
// --------------------------------------------------------------------

@riverpod
SearchRemoteDataSource searchRemoteDataSource(Ref ref) {
  return SupabaseSearchRemoteDataSource(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
SearchRepository searchRepository(Ref ref) {
  return SearchRepositoryImpl(
    searchRemoteDataSource: ref.watch(searchRemoteDataSourceProvider),
  );
}

//---------------------------------------------------------------------
// UseCases (DI only)
//---------------------------------------------------------------------

@riverpod
SearchUsersUseCase searchUsersUseCase(Ref ref) {
  return SearchUsersUseCase(
    searchRepository: ref.watch(searchRepositoryProvider),
  );
}

@riverpod
SearchPostsUseCase searchPostsUseCase(Ref ref) {
  return SearchPostsUseCase(
    searchRepository: ref.watch(searchRepositoryProvider),
  );
}
