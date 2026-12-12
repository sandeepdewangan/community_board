import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/presentation_failure_exception.dart';
import '../../../core/errors/unexpected_failure.dart';
import '../presentation/providers/post_providers.dart';
import 'comment_list_state.dart';

part 'comment_list_controller.g.dart';

const _commentPageSize = 10;

@riverpod
class CommentListController extends _$CommentListController {
  @override
  Future<CommentListState> build(String postId) async {
    final useCase = ref.watch(getCommentsUsecaseProvider);
    final result = await useCase(
      GetCommentsParams(postId: postId, limit: _commentPageSize, offset: 0),
    );
    return result.fold(
      (failure) => throw PresentationFailureException(failure),
      (comments) => CommentListState(
        status: CommentListStatus.loaded,
        comments: comments,
        hasReachedMax: comments.length < _commentPageSize,
      ),
    );
  }

  bool _isRefreshBlocked(CommentListState current) {
    return current.status == CommentListStatus.fetchingNextPage ||
        current.status == CommentListStatus.refreshing ||
        current.status == CommentListStatus.refilling;
  }

  Future<void> refresh() async {
    final snapshot = state.value;
    if (snapshot == null || state.isLoading) return;
    if (_isRefreshBlocked(snapshot)) return;
    state = AsyncData(snapshot.copyWith(status: CommentListStatus.refreshing));
    try {
      if (!ref.mounted) return;
      final useCase = ref.read(getCommentsUsecaseProvider);
      final result = await useCase(
        GetCommentsParams(
          postId: postId,
          offset: 0,
          limit: _commentPageSize,
        ),
      );
      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: CommentListStatus.loaded,
            transientFailure: () => failure,
          ),
          (comments) => latest.copyWith(
            status: CommentListStatus.loaded,
            comments: comments,
            hasReachedMax: comments.length < _commentPageSize,
          ),
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          status: CommentListStatus.loaded,
          transientFailure: () => logUnexpectedFailure(e, st),
        ),
      );
    }
  }

  Future<void> fetchNextPage() async {
    final snapshot = state.value;
    if (snapshot == null || state.isLoading) return;
    if (snapshot.hasReachedMax ||
        snapshot.status == CommentListStatus.fetchingNextPage ||
        snapshot.status == CommentListStatus.refreshing ||
        snapshot.status == CommentListStatus.refilling) {
      return;
    }
    // Show the loading indicator
    state = AsyncData(
      snapshot.copyWith(status: CommentListStatus.fetchingNextPage),
    );

    // Fetch the next page
    try {
      await Future.delayed(const Duration(seconds: 1));
      // what if the user left the screen, memory leak will occured. Use if mounted.
      if (!ref.mounted) return; // Is this controller still alive?
      final useCase = ref.read(getCommentsUsecaseProvider);
      final result = await useCase(
        GetCommentsParams(
          postId: postId,
          offset: snapshot.comments.length,
          limit: _commentPageSize,
        ),
      );
      if (!ref.mounted) return;
      // latest can become null when invalidate or refresh is called in between.
      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: CommentListStatus.loaded,
            transientFailure: () => failure,
          ),
          (newPosts) => latest.copyWith(
            status: CommentListStatus.loaded,
            comments: [...latest.comments, ...newPosts],
            hasReachedMax: newPosts.length < _commentPageSize,
          ),
        ),
      );
    } catch (e, st) {
      // Prevent infinity loading
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          status: CommentListStatus.loaded,
          transientFailure: () => logUnexpectedFailure(e, st),
        ),
      );
    }
  }

  void consumeTransientFailure() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(transientFailure: () => null));
  }
}
