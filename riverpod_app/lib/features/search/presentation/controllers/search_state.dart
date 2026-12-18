import 'package:core/errors.dart';
import 'package:domain/auth.dart';
import 'package:domain/post.dart';
import 'package:equatable/equatable.dart';

enum SearchStatus { initial, loadingUsers, loadingPosts, loaded, failure }

class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.users = const [],
    this.posts = const [],
    this.query = '',
    this.currentTabIndex = 0,
    this.failure,
  });

  final SearchStatus status;
  final List<UserEntity> users;
  final List<PostDisplay> posts;
  final String query;
  final int currentTabIndex;
  final Failure? failure;

  @override
  List<Object?> get props {
    return [status, users, posts, query, currentTabIndex, failure];
  }

  SearchState copyWith({
    SearchStatus? status,
    List<UserEntity>? users,
    List<PostDisplay>? posts,
    String? query,
    int? currentTabIndex,
    Failure? Function()? failure,
  }) {
    return SearchState(
      status: status ?? this.status,
      users: users ?? this.users,
      posts: posts ?? this.posts,
      query: query ?? this.query,
      currentTabIndex: currentTabIndex ?? this.currentTabIndex,
      failure: failure != null ? failure() : this.failure,
    );
  }
}
