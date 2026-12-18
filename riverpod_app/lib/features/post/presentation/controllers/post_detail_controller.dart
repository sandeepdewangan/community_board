// import 'package:core/errors.dart';
import 'package:domain/post.dart';
// import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/errors/unexpected_failure.dart';
import '../providers/post_providers.dart';
import 'post_detail_state.dart';

part 'post_detail_controller.g.dart';

@riverpod
class PostDetailController extends _$PostDetailController {
  @override
  Future<PostDetailState> build(String postId) async {
    final useCase = ref.watch(getPostDetailUseCaseProvider);
    final result = await useCase(postId);

    return result.fold(
      (failure) => throw PresentationFailureException(failure),
      (post) => PostDetailState(post: post),
    );
  }

  Future<void> refresh() async {
    final snapshot = state.value;
    if (snapshot == null) return;
    if (snapshot.isRefreshing) return;

    state = AsyncData(
      snapshot.copyWith(isRefreshing: true, transientFailure: () => null),
    );

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (!ref.mounted) return;

      final useCase = ref.read(getPostDetailUseCaseProvider);
      final result = await useCase(postId);

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            isRefreshing: false,
            transientFailure: () => failure,
          ),
          (post) {
            ref
                .read(globalEventBusProvider)
                .add(PostUpdatedDispatched(post: post));
            return latest.copyWith(
              post: post,
              isRefreshing: false,
              transientFailure: () => null,
            );
          },
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          isRefreshing: false,
          transientFailure: () => logUnexpectedFailure(e, st),
        ),
      );
    }
  }

  Future<void> toggleLike(PostDisplay post) async {
    final useCase = ref.read(toggleLikeUseCaseProvider);
    final original = post;
    final optimistic = original.copyWith(
      currentUserLiked: !original.currentUserLiked,
      likesCount: original.currentUserLiked
          ? original.likesCount - 1
          : original.likesCount + 1,
    );
    applyUpdatedPost(optimistic);

    // await Future.delayed(const Duration(seconds: 1));
    // if (!ref.mounted) return;
    // final result = const Left<Failure, LikeResult>(
    //   ServerFailure(message: 'Toggle Like Failure'),
    // );

    final result = await useCase(original.postId);

    if (!ref.mounted) return;

    final latestSnapshot = state.value;
    if (latestSnapshot == null) return;

    final latestPost = latestSnapshot.post;

    result.fold(
      (failure) {
        applyUpdatedPost(
          latestPost.copyWith(
            currentUserLiked: original.currentUserLiked,
            likesCount: original.likesCount,
          ),
        );
        throw PresentationFailureException(failure);
      },
      (likeResult) {
        final authoritative = latestPost.copyWith(
          currentUserLiked: likeResult.liked,
          likesCount: likeResult.likesCount,
        );
        applyUpdatedPost(authoritative);
        ref
            .read(globalEventBusProvider)
            .add(PostUpdatedDispatched(post: authoritative));
      },
    );
  }

  void applyUpdatedPost(PostDisplay updated) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(post: updated, transientFailure: () => null),
    );
  }

  void consumeTransientFailure() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(transientFailure: () => null));
  }
}
