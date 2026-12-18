import 'package:domain/auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../providers/profile_providers.dart';

part 'user_profile_controller.g.dart';

@riverpod
class UserProfileController extends _$UserProfileController {
  @override
  Future<UserEntity> build(String userId) async {
    final useCase = ref.watch(getProfileUseCaseProvider);
    final result = await useCase(userId);

    return result.fold(
      (failure) => throw PresentationFailureException(failure),
      (profile) => profile,
    );
  }
}
