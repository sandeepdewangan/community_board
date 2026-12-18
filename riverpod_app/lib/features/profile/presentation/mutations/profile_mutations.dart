import 'package:core/errors.dart';
import 'package:domain/auth.dart';
import 'package:domain/profile.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/my_profile_controller.dart';
import '../providers/profile_providers.dart';

final updateProfileMutation = Mutation<UserEntity>();

Future<UserEntity> runUpdateProfile({
  required WidgetRef ref,
  required UpdateProfileParams params,
}) async {
  return await updateProfileMutation(params.userId).run(ref, (tsx) async {
    final myId = tsx.get(authControllerProvider).user?.id;
    if (myId == null) {
      throw PresentationFailureException(
        const AuthenticationFailure(message: 'User not logged in'),
      );
    }
    if (myId != params.userId) {
      throw PresentationFailureException(
        const PermissionFailure(message: 'Cannot update another user profile'),
      );
    }

    final useCase = tsx.get(updateProfileUseCaseProvider);
    final result = await useCase(params);

    return result.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (updatedProfile) {
        tsx
            .get(globalEventBusProvider)
            .add(ProfileUpdatedDispatched(profile: updatedProfile));
        tsx
            .get(myProfileControllerProvider.notifier)
            .applyUpdatedProfile(updatedProfile);

        return updatedProfile;
      },
    );
  });
}
