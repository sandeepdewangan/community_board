import 'package:core/errors.dart';
import 'package:domain/auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../providers/profile_providers.dart';

part 'my_profile_controller.g.dart';

@riverpod
class MyProfileController extends _$MyProfileController {
  @override
  Future<UserEntity> build() async {
    final userId = ref.watch(authControllerProvider).user?.id;
    if (userId == null) {
      throw PresentationFailureException(
        const AuthenticationFailure(message: 'User not logged in'),
      );
    }

    final useCase = ref.watch(getProfileUseCaseProvider);
    final result = await useCase(userId);

    return result.fold(
      (failure) => throw PresentationFailureException(failure),
      (profile) => profile,
    );
  }

  void applyUpdatedProfile(UserEntity updated) {
    state = AsyncData(updated);
  }
}
