import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/bus/global_event.dart';
import '../../../core/bus/provider/global_event_bus_provider.dart';
import '../../../core/errors/unexpected_failure.dart';
import '../presentation/providers/post_providers.dart';
import 'post_list_state.dart';

part 'post_list_controller.g.dart';

const _pageSize = 5;

@riverpod
class PostListController extends _$PostListController {
  @override
  FutureOr<PostListState> build() async {
    final bus = ref.watch(globalEventBusProvider);
    final sub = bus.stream.listen(_onGlobalEvent);
    ref.onDispose(sub.cancel);

    final useCase = ref.watch(getPostUsecaseProvider);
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
    // Show the loading indicator
    state = AsyncData(
      snapshot.copyWith(status: PostListStatus.fetchingNextPage),
    );

    // Fetch the next page
    try {
      await Future.delayed(const Duration(seconds: 2));
      // what if the user left the screen, memory leak will occured. Use if mounted.
      if (!ref.mounted) return; // Is this controller still alive?
      final useCase = ref.read(getPostUsecaseProvider);
      final result = await useCase(
        GetPostsParams(offset: snapshot.posts.length, limit: _pageSize),
      );
      if (!ref.mounted) return;
      // latest can become null when invalidate or refresh is called in between.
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
      // Prevent infinity loading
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
    if (snapshot.hasReachedMax ||
        snapshot.status == PostListStatus.fetchingNextPage ||
        snapshot.status == PostListStatus.refreshing ||
        snapshot.status == PostListStatus.refilling) {
      return;
    }
    state = AsyncData(snapshot.copyWith(status: PostListStatus.refreshing));

    try {
      final useCase = ref.read(getPostUsecaseProvider);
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

  bool _shouldDeferGloalEvent(PostListState current) {
    if (current.status == PostListStatus.fetchingNextPage) return false;

    // return true to ignore the event
    // becasue these two events are fetching from database. Needs to be handled to avoid duplicacy.
    return current.status == PostListStatus.refreshing ||
        current.status == PostListStatus.refilling;
  }

  void _onGlobalEvent(GlobalEvent event) {
    final current = state.value;
    if (current == null) return;
    if (_shouldDeferGloalEvent(current)) return;
    // Trigger event to update
    switch (event) {
      case PostCreatedDispatched(:final post):
        // prepend new post
        prependNewPost(post);
        // scroll to top
        requestScrollToTop();
      case PostUpdatedDispatched(:final post):
        applyUpdatedPost(post);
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
        scrollToTopEventId: () => DateTime.now().microsecondsSinceEpoch,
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

  void consumeScrollEvent() {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(scrollToTopEventId: () => null));
  }
}
