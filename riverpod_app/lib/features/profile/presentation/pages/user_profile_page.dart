import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/constants.dart';
import 'package:domain/auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/widgets/async_error_retry.dart';
import '../../../post/presentation/controllers/my_post_list_controller.dart';
import '../../../post/presentation/widgets/my_post_list.dart';
import '../controllers/user_profile_controller.dart';

class UserProfilePage extends ConsumerWidget {
  const UserProfilePage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProfile = ref.watch(userProfileControllerProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: asyncProfile.maybeWhen(
          orElse: () => const Text('User Profile'),
          data: (profile) => Text(profile.username),
        ),
      ),
      body: asyncProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AsyncErrorRetryCentered(
          message: presentationFailureMessage(error),
          onRetry: () => ref.invalidate(userProfileControllerProvider(userId)),
        ),
        data: (profile) => _ProfileContent(profile: profile),
      ),
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.profile});

  final UserEntity profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        final _ = await ref.refresh(
          userProfileControllerProvider(profile.id).future,
        );
        if (profile.role == Roles.admin) {
          await ref
              .read(myPostListControllerProvider(profile.id).notifier)
              .refresh();
        }
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
              notification.metrics.maxScrollExtent - 200) {
            if (profile.role == Roles.admin) {
              ref
                  .read(myPostListControllerProvider(profile.id).notifier)
                  .fetchNextPage();
            }
          }
          return false;
        },
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 60,
                  child: profile.avatarUrl == null
                      ? const Icon(Icons.person, size: 60)
                      : ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: profile.avatarUrl!,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(strokeWidth: 2),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error_outline, size: 18),
                            fit: BoxFit.cover,
                            width: 120,
                            height: 120,
                          ),
                        ),
                ),
                const SizedBox(height: 24),
                Text(
                  profile.username,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Role: ${profile.role}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),

                if (profile.role == Roles.admin) ...[
                  const SizedBox(height: 32),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      "${profile.username}'s Posts",
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  MyPostList(userId: profile.id),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
