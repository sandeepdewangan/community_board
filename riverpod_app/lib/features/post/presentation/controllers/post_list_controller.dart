import 'dart:async';

import 'package:domain/auth.dart';
import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/errors/unexpected_failure.dart';
import '../providers/post_providers.dart';
import 'post_list_state.dart';

part 'post_list_controller.g.dart';

const _pageSize = 5;

@riverpod
class PostListController extends _$PostListController {
  @override
  Future<PostListState> build() async {
    final bus = ref.watch(globalEventBusProvider);
    final sub = bus.stream.listen(_onGlobalEvent);
    ref.onDispose(sub.cancel);

    final useCase = ref.watch(getPostsUseCaseProvider);
    final result = await useCase(
      const GetPostsParams(offset: 0, limit: _pageSize),
    );

    return result.fold(
      (failure) =>
          PostListState(status: PostListStatus.failure, failure: failure),
      (posts) => PostListState(
        status: PostListStatus.loaded,
        posts: posts,
        hasReachedMax: posts.length < _pageSize,
      ),
    );
  }

  Future<void> fetchNextPage() async {
    final snapshot = state.value;
    if (snapshot == null || state.isLoading) return;
    if (snapshot.hasReachedMax ||
        snapshot.status == PostListStatus.fetchingNextPage ||
        snapshot.status == PostListStatus.refreshing ||
        snapshot.status == PostListStatus.refilling) {
      return;
    }

    state = AsyncData(
      snapshot.copyWith(status: PostListStatus.fetchingNextPage),
    );

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (!ref.mounted) return;

      final useCase = ref.read(getPostsUseCaseProvider);
      final result = await useCase(
        GetPostsParams(offset: snapshot.posts.length, limit: _pageSize),
      );

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: PostListStatus.loaded,
            transientFailure: () => failure,
          ),
          (newPosts) => latest.copyWith(
            status: PostListStatus.loaded,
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
          status: PostListStatus.loaded,
          transientFailure: () => logUnexpectedFailure(e, st),
        ),
      );
    }
  }

  Future<void> refresh() async {
    final snapshot = state.value;
    if (snapshot == null || state.isLoading) return;
    if (snapshot.status == PostListStatus.refreshing ||
        snapshot.status == PostListStatus.refilling ||
        snapshot.status == PostListStatus.fetchingNextPage) {
      return;
    }

    state = AsyncData(snapshot.copyWith(status: PostListStatus.refreshing));

    try {
      final useCase = ref.read(getPostsUseCaseProvider);
      final result = await useCase(
        const GetPostsParams(offset: 0, limit: _pageSize),
      );

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: PostListStatus.loaded,
            transientFailure: () => failure,
          ),
          (posts) => latest.copyWith(
            status: PostListStatus.loaded,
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
          status: PostListStatus.loaded,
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

  bool _shouldDeferGlobalEvent(PostListState current) {
    if (current.status == PostListStatus.fetchingNextPage) return false;
    return current.status == PostListStatus.refreshing ||
        current.status == PostListStatus.refilling;
  }

  void _onGlobalEvent(GlobalEvent event) {
    final current = state.value;
    if (current == null) return;
    if (_shouldDeferGlobalEvent(current)) return;

    switch (event) {
      case PostCreatedDispatched(:final post):
        prependNewPost(post);
        requestScrollToTop();
      case PostUpdatedDispatched(:final post):
        applyUpdatedPost(post);
      case PostDeletedDispatched(:final postId):
        _removePostAndMaybeRefill(postId);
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

  void _removePostAndMaybeRefill(String postId) {
    final current = state.value;
    if (current == null) return;
    final newPosts = current.posts.where((p) => p.postId != postId).toList();
    if (newPosts.length == current.posts.length) return;
    state = AsyncData(current.copyWith(posts: newPosts));
    unawaited(_refillAfterDelete());
  }

  Future<void> _refillAfterDelete() async {
    final snapshot = state.value;
    if (snapshot == null) return;
    if (snapshot.hasReachedMax) return;

    state = AsyncData(snapshot.copyWith(status: PostListStatus.refilling));

    try {
      final useCase = ref.read(getPostsUseCaseProvider);
      final result = await useCase(
        GetPostsParams(offset: snapshot.posts.length, limit: 1),
      );

      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;

      state = AsyncData(
        result.fold(
          (failure) => latest.copyWith(
            status: PostListStatus.loaded,
            transientFailure: () => failure,
          ),
          (newPosts) {
            if (newPosts.isNotEmpty) {
              return latest.copyWith(
                status: PostListStatus.loaded,
                posts: [...latest.posts, ...newPosts],
              );
            }
            return latest.copyWith(
              status: PostListStatus.loaded,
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
          status: PostListStatus.loaded,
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
