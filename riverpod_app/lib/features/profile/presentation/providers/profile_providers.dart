import 'package:data_supabase/profile.dart';
import 'package:domain/profile.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/supabase_providers.dart';

part 'profile_providers.g.dart';

//-------------------------------------------------------------------
// Data sources / repositories (DI only)
//-------------------------------------------------------------------

@riverpod
ProfileRemoteDataSource profileRemoteDataSource(Ref ref) {
  return SupabaseProfileRemoteDataSource(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepositoryImpl(
    profileRemoteDataSource: ref.watch(profileRemoteDataSourceProvider),
  );
}

//-------------------------------------------------------------------
// UseCases (DI only)
//-------------------------------------------------------------------

@riverpod
GetProfileUseCase getProfileUseCase(Ref ref) {
  return GetProfileUseCase(
    profileRepository: ref.watch(profileRepositoryProvider),
  );
}

@riverpod
UpdateProfileUseCase updateProfileUseCase(Ref ref) {
  return UpdateProfileUseCase(
    profileRepository: ref.watch(profileRepositoryProvider),
  );
}
