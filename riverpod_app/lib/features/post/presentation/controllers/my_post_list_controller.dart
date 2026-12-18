import 'dart:async';

import 'package:domain/auth.dart';
import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/errors/unexpected_failure.dart';
import '../providers/post_providers.dart';
import 'my_post_list_state.dart';

part 'my_post_list_controller.g.dart';

const _pageSize = 5;

@riverpod
class MyPostListController extends _$MyPostListController {
  @override
  Future<MyPostListState> build(String userId) async {
    final bus = ref.watch(globalEventBusProvider);
    final sub = bus.stream.listen(_onGlobalEvent);
    ref.onDispose(sub.cancel);

    final useCase = ref.watch(getMyPostsUseCaseProvider);
    final result = await useCase(
      GetMyPostsParams(userId: userId, offset: 0, limit: _pageSize),
    );

    return result.fold(
      (failure) =>
          MyPostListState(status: MyPostListStatus.failure, failure: failure),
      (posts) => MyPostListState(
        status: MyPostListStatus.loaded,
        posts: posts,
        hasReachedMax: posts.length < _pageSize,
      ),
    );
  }

  Future<void> fetchNextPage() async {
    final snapshot = state.value;
    if (snapshot == null || state.isLoading) return;
    if (snapshot.hasReachedMax ||
        snapshot.status == MyPostListStatus.fetchingNextPage ||
        snapshot.status == MyPostListStatus.refreshing ||
        snapshot.status == MyPostListStatus.refilling) {
      return;
    }

    state = AsyncData(
      snapshot.copyWith(status: MyPostListStatus.fetchingNextPage),
    );

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (!ref.mounted) return;

      final useCase = ref.read(getMyPostsUseCaseProvider);
      final result = await useCase(
        GetMyPostsParams(
          userId: userId,
          offset: snapshot.posts.length,
          limit: _pageSize,
        ),
      );

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: MyPostListStatus.loaded,
            transientFailure: () => failure,
          ),
          (newPosts) => latest.copyWith(
            status: MyPostListStatus.loaded,
            posts: [...latest.posts, ...newPosts],
            hasReachedMax: newPosts.length < _pageSize,
          ),
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          status: MyPostListStatus.loaded,
          transientFailure: () => logUnexpectedFailure(e, st),
        ),
      );
    }
  }

  Future<void> refresh() async {
    final snapshot = state.value;
    if (snapshot == null || state.isLoading) return;
    if (snapshot.status == MyPostListStatus.refreshing ||
        snapshot.status == MyPostListStatus.refilling ||
        snapshot.status == MyPostListStatus.fetchingNextPage) {
      return;
    }

    state = AsyncData(snapshot.copyWith(status: MyPostListStatus.refreshing));

    try {
      final useCase = ref.read(getMyPostsUseCaseProvider);
      final result = await useCase(
        GetMyPostsParams(userId: userId, offset: 0, limit: _pageSize),
      );

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: MyPostListStatus.loaded,
            transientFailure: () => failure,
          ),
          (posts) => latest.copyWith(
            status: MyPostListStatus.loaded,
            posts: posts,
            hasReachedMax: posts.length < _pageSize,
          ),
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          status: MyPostListStatus.loaded,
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

  bool _shouldDeferGlobalEvent(MyPostListState current) {
    if (current.status == MyPostListStatus.fetchingNextPage) return false;
    return current.status == MyPostListStatus.refreshing ||
        current.status == MyPostListStatus.refilling;
  }

  void _onGlobalEvent(GlobalEvent event) {
    final current = state.value;
    if (current == null) return;
    if (_shouldDeferGlobalEvent(current)) return;

    final ownerId = userId;

    switch (event) {
      case PostCreatedDispatched(:final post):
        if (post.authorId != ownerId) return;
        prependNewPost(post);
        requestScrollToTop();
      case PostUpdatedDispatched(:final post):
        applyUpdatedPost(post);
      case PostDeletedDispatched(:final postId):
        _removePostAndMaybeRefill(ownerId, postId);
      case ProfileUpdatedDispatched(:final profile):
        _applyProfileToPosts(profile);
    }
  }

  void prependNewPost(PostDisplay newPost) {
    final current = state.value;
    if (current == null) return;

    if (current.posts.any((p) => p.postId == newPost.postId)) return;

    state = AsyncData(current.copyWith(posts: [newPost, ...current.posts]));
  }

  void requestScrollToTop() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        scrollToTopEventId: () => DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  void applyUpdatedPost(PostDisplay updated) {
    final current = state.value;
    if (current == null) return;

    final idx = current.posts.indexWhere((p) => p.postId == updated.postId);
    if (idx == -1) return;
    final next = List<PostDisplay>.from(current.posts);
    next[idx] = updated;
    state = AsyncData(current.copyWith(posts: next));
  }

  void _removePostAndMaybeRefill(String userId, String postId) {
    final current = state.value;
    if (current == null) return;
    final newPosts = current.posts.where((p) => p.postId != postId).toList();
    if (newPosts.length == current.posts.length) return;
    state = AsyncData(current.copyWith(posts: newPosts));
    unawaited(_refillAfterDelete(userId));
  }

  Future<void> _refillAfterDelete(String userId) async {
    final snapshot = state.value;
    if (snapshot == null) return;
    if (snapshot.hasReachedMax) return;

    state = AsyncData(snapshot.copyWith(status: MyPostListStatus.refilling));

    try {
      final useCase = ref.read(getMyPostsUseCaseProvider);
      final result = await useCase(
        GetMyPostsParams(
          userId: userId,
          offset: snapshot.posts.length,
          limit: 1,
        ),
      );

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: MyPostListStatus.loaded,
            transientFailure: () => failure,
          ),
          (newPosts) {
            if (newPosts.isNotEmpty) {
              return latest.copyWith(
                status: MyPostListStatus.loaded,
                posts: [...latest.posts, ...newPosts],
              );
            }
            return latest.copyWith(
              status: MyPostListStatus.loaded,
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
          status: MyPostListStatus.loaded,
          transientFailure: () => logUnexpectedFailure(e, st),
        ),
      );
    }
  }

  void _applyProfileToPosts(UserEntity profile) {
    final current = state.value;
    if (current == null) return;
    final newPosts = current.posts.map((post) {
      if (post.authorId == profile.id) {
        return post.copyWith(
          authorUsername: profile.username,
          authorAvatarUrl: () => profile.avatarUrl,
        );
      }
      return post;
    }).toList();
    state = AsyncData(current.copyWith(posts: newPosts));
  }

  void consumeScrollEvent() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(scrollToTopEventId: () => null));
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

    final result = await useCase(original.postId);

    if (!ref.mounted) return;

    final latestSnapshot = state.value;
    if (latestSnapshot == null) return;

    final idx = latestSnapshot.posts.indexWhere(
      (p) => p.postId == original.postId,
    );
    final latestPost = idx == -1 ? original : latestSnapshot.posts[idx];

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
}
