import 'package:core/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/widgets/async_error_retry.dart';
import '../controllers/my_post_list_controller.dart';
import '../controllers/my_post_list_state.dart';
import '../mutations/my_post_list_mutations.dart';
import 'post_card.dart';

class MyPostList extends ConsumerWidget {
  const MyPostList({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<MyPostListState>>(
      myPostListControllerProvider(userId),
      (previous, next) {
        final prevFailure = previous?.value?.transientFailure;
        final nextFailure = next.value?.transientFailure;
        final didFail = prevFailure == null && nextFailure != null;

        if (didFail) {
          if (!context.mounted) return;
          showErrorSnackbar(context, message: nextFailure.message);
          ref
              .read(myPostListControllerProvider(userId).notifier)
              .consumeTransientFailure();
        }
      },
    );

    final asyncState = ref.watch(myPostListControllerProvider(userId));

    return asyncState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AsyncErrorRetryCentered(
        message: presentationFailureMessage(error),
        onRetry: () => ref.invalidate(myPostListControllerProvider(userId)),
      ),
      data: (state) {
        switch (state.status) {
          case MyPostListStatus.failure:
            return AsyncErrorRetryCentered(
              message: state.failure?.message ?? 'Unknown error',
              onRetry: () =>
                  ref.invalidate(myPostListControllerProvider(userId)),
            );
          default:
            return _buildList(context, ref, state);
        }
      },
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    MyPostListState state,
  ) {
    if (state.posts.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Text('No posts yet!'),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.hasReachedMax
          ? state.posts.length
          : state.posts.length + 1,
      itemBuilder: (itemContext, index) {
        if (index >= state.posts.length) {
          return state.status == MyPostListStatus.fetchingNextPage
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              : const SizedBox.shrink();
        }

        final post = state.posts[index];
        return PostCard(
          post: post,
          isToggleLikePending: ref.watch(
            myPostToggleLikeMutation(post.postId),
          ) is MutationPending<void>,
          onToggleLike: () async {
            try {
              await runMyPostToggleLike(ref: ref, userId: userId, post: post);
            } catch (error) {
              if (!context.mounted) return;
              showErrorSnackbar(
                context,
                message: presentationFailureMessage(error),
              );
            }
          },
        );
      },
    );
  }
}
