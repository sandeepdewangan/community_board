import 'dart:async';

import 'package:domain/auth.dart';
import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/errors/unexpected_failure.dart';
import '../../../post/presentation/providers/post_providers.dart';
import '../providers/search_providers.dart';
import 'search_state.dart';

part 'search_controller.g.dart';

const _debounceDuration = Duration(milliseconds: 500);

@riverpod
class SearchController extends _$SearchController {
  Timer? _debounceTimer;

  @override
  SearchState build() {
    final bus = ref.watch(globalEventBusProvider);
    final sub = bus.stream.listen(_onGlobalEvent);
    ref.onDispose(() {
      _debounceTimer?.cancel();
      sub.cancel();
    });

    return const SearchState();
  }

  void _onGlobalEvent(GlobalEvent event) {
    final current = state;
    if (current.status != SearchStatus.loaded) return;

    switch (event) {
      case PostUpdatedDispatched(:final post):
        applyUpdatedPost(post);
      case PostDeletedDispatched(:final postId):
        _removePost(postId);
      case ProfileUpdatedDispatched(:final profile):
        _applyProfile(profile);
      case _:
    }
  }

  void applyUpdatedPost(PostDisplay updated) {
    final current = state;
    final idx = current.posts.indexWhere((p) => p.postId == updated.postId);
    if (idx == -1) return;
    final next = List<PostDisplay>.from(current.posts);
    next[idx] = updated;
    state = current.copyWith(posts: next);
  }

  void _removePost(String postId) {
    final current = state;
    final newPosts = current.posts.where((p) => p.postId != postId).toList();
    if (newPosts.length == current.posts.length) return;
    state = current.copyWith(posts: newPosts);
  }

  void _applyProfile(UserEntity profile) {
    final current = state;
    final newPosts = current.posts.map((post) {
      if (post.authorId == profile.id) {
        return post.copyWith(
          authorUsername: profile.username,
          authorAvatarUrl: () => profile.avatarUrl,
        );
      }
      return post;
    }).toList();
    final newUsers = current.users.map((user) {
      if (user.id == profile.id) {
        return profile;
      }
      return user;
    }).toList();
    state = current.copyWith(posts: newPosts, users: newUsers);
  }

  void setQuery(String query) {
    final current = state;
    state = current.copyWith(query: query);
    _scheduleSearch();
  }

  void _scheduleSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounceDuration, () {
      unawaited(executeNow());
    });
  }

  Future<void> executeNow() async {
    final snapshot = state;
    final query = snapshot.query.trim();

    if (query.isEmpty) {
      state = snapshot.copyWith(
        status: SearchStatus.loaded,
        users: [],
        posts: [],
        failure: () => null,
      );
      return;
    }

    if (snapshot.currentTabIndex == 0) {
      state = snapshot.copyWith(
        status: SearchStatus.loadingUsers,
        users: [],
        failure: () => null,
      );
      try {
        final useCase = ref.read(searchUsersUseCaseProvider);
        final result = await useCase(query);
        if (!ref.mounted) return;
        final latest = state;
        state = result.fold(
          (failure) => latest.copyWith(
            status: SearchStatus.failure,
            failure: () => failure,
          ),
          (users) => latest.copyWith(
            status: SearchStatus.loaded,
            users: users,
            failure: () => null,
          ),
        );
      } catch (e, st) {
        if (!ref.mounted) return;
        final latest = state;
        state = latest.copyWith(
          status: SearchStatus.failure,
          failure: () => logUnexpectedFailure(e, st),
        );
      }
      return;
    }

    if (query.length < 2) {
      state = snapshot.copyWith(
        status: SearchStatus.loaded,
        posts: [],
        failure: () => null,
      );
      return;
    }

    state = snapshot.copyWith(
      status: SearchStatus.loadingPosts,
      posts: [],
      failure: () => null,
    );

    try {
      final useCase = ref.read(searchPostsUseCaseProvider);
      final result = await useCase(query);
      if (!ref.mounted) return;
      final latest = state;
      state = result.fold(
        (failure) => latest.copyWith(
          status: SearchStatus.failure,
          failure: () => failure,
        ),
        (posts) => latest.copyWith(
          status: SearchStatus.loaded,
          posts: posts,
          failure: () => null,
        ),
      );
    } catch (e, st) {
      if (!ref.mounted) return;
      final latest = state;
      state = latest.copyWith(
        status: SearchStatus.failure,
        failure: () => logUnexpectedFailure(e, st),
      );
    }
  }

  void setTabIndex(int tabIndex) {
    final current = state;
    state = current.copyWith(currentTabIndex: tabIndex);
    _scheduleSearch();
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

    final latestSnapshot = state;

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
