import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/errors/unexpected_failure.dart';
import '../providers/post_providers.dart';
import 'comment_list_state.dart';

part 'comment_list_controller.g.dart';

const _commentPageSize = 2;

@riverpod
class CommentListController extends _$CommentListController {
  @override
  Future<CommentListState> build(String postId) async {
    final useCase = ref.watch(getCommentsUseCaseProvider);
    final result = await useCase(
      GetCommentsParams(postId: postId, offset: 0, limit: _commentPageSize),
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
      await Future.delayed(const Duration(seconds: 1));

      if (!ref.mounted) return;

      final useCase = ref.read(getCommentsUseCaseProvider);
      final result = await useCase(
        GetCommentsParams(postId: postId, offset: 0, limit: _commentPageSize),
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

    state = AsyncData(
      snapshot.copyWith(status: CommentListStatus.fetchingNextPage),
    );

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (!ref.mounted) return;

      final useCase = ref.read(getCommentsUseCaseProvider);
      final result = await useCase(
        GetCommentsParams(
          postId: postId,
          offset: snapshot.comments.length,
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
          (newComments) => latest.copyWith(
            status: CommentListStatus.loaded,
            comments: [...latest.comments, ...newComments],
            hasReachedMax: newComments.length < _commentPageSize,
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

  Future<void> refillAfterDelete() async {
    final snapshot = state.value;
    if (snapshot == null || snapshot.hasReachedMax) return;

    state = AsyncData(snapshot.copyWith(status: CommentListStatus.refilling));

    try {
      final useCase = ref.read(getCommentsUseCaseProvider);
      final result = await useCase(
        GetCommentsParams(
          postId: postId,
          offset: snapshot.comments.length,
          limit: 1,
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
          (newComments) {
            if (newComments.isNotEmpty) {
              return latest.copyWith(
                status: CommentListStatus.loaded,
                comments: [...latest.comments, ...newComments],
              );
            }
            return latest.copyWith(
              status: CommentListStatus.loaded,
              hasReachedMax: true,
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

  void prependComment(CommentDisplay comment) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        comments: [comment, ...current.comments],
        status: CommentListStatus.loaded,
      ),
    );
  }

  void removeComment(String commentId) {
    final current = state.value;
    if (current == null) return;
    final next = current.comments.where((c) => c.id != commentId).toList();
    state = AsyncData(
      current.copyWith(comments: next, status: CommentListStatus.loaded),
    );
  }

  void replaceComment(CommentDisplay updated) {
    final current = state.value;
    if (current == null) return;
    final next = current.comments.map((c) {
      return c.id == updated.id ? updated : c;
    }).toList();
    state = AsyncData(
      current.copyWith(comments: next, status: CommentListStatus.loaded),
    );
  }
}
