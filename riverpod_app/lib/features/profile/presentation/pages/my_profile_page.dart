import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/constants.dart';
import 'package:domain/auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/widgets/async_error_retry.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../post/presentation/controllers/my_post_list_controller.dart';
import '../../../post/presentation/controllers/my_post_list_state.dart';
import '../../../post/presentation/widgets/my_post_list.dart';
import '../controllers/my_profile_controller.dart';

class MyProfilePage extends ConsumerWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProfile = ref.watch(myProfileControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            onPressed: () {
              context.pushNamed(RouteNames.profileEdit);
            },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: asyncProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AsyncErrorRetryCentered(
          message: presentationFailureMessage(error),
          onRetry: () => ref.invalidate(myProfileControllerProvider),
          spacing: 20,
        ),
        data: (profile) => _ProfileContent(profile: profile),
      ),
      floatingActionButton:
          ref.watch(authControllerProvider).user?.role == Roles.admin
          ? FloatingActionButton(
              heroTag: null,
              onPressed: () {
                context.push(RoutePaths.postCreate);
              },
              tooltip: 'Create Post',
              child: const Icon(Icons.add),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _ProfileContent extends ConsumerStatefulWidget {
  const _ProfileContent({required this.profile});

  final UserEntity profile;

  @override
  ConsumerState<_ProfileContent> createState() => _ProfileContentState();
}

class _ProfileContentState extends ConsumerState<_ProfileContent> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    if (profile.role == Roles.admin) {
      ref.listen<AsyncValue<MyPostListState>>(
        myPostListControllerProvider(profile.id),
        (previous, next) {
          final prevScrollId = previous?.value?.scrollToTopEventId;
          final nextScrollId = next.value?.scrollToTopEventId;
          final didScroll =
              prevScrollId != nextScrollId && nextScrollId != null;

          if (didScroll) {
            if (!mounted) return;
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                0.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
            ref
                .read(myPostListControllerProvider(profile.id).notifier)
                .consumeScrollEvent();
          }
        },
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final _ = await ref.refresh(myProfileControllerProvider.future);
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
          controller: _scrollController,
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
                                const CircularProgressIndicator(),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error_outline),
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
                      'My Posts',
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
