import 'package:core/errors.dart';
import 'package:domain/post.dart';
import 'package:equatable/equatable.dart';

enum MyPostListStatus {
  initial,
  loaded,
  failure,
  fetchingNextPage,
  refreshing,
  refilling,
}

class MyPostListState extends Equatable {
  const MyPostListState({
    this.status = MyPostListStatus.initial,
    this.posts = const [],
    this.hasReachedMax = false,
    this.failure,
    this.transientFailure,
    this.scrollToTopEventId,
  });

  final MyPostListStatus status;
  final List<PostDisplay> posts;
  final bool hasReachedMax;
  final Failure? failure;
  final Failure? transientFailure;
  final int? scrollToTopEventId;

  @override
  List<Object?> get props {
    return [
      status,
      posts,
      hasReachedMax,
      failure,
      transientFailure,
      scrollToTopEventId,
    ];
  }

  MyPostListState copyWith({
    MyPostListStatus? status,
    List<PostDisplay>? posts,
    bool? hasReachedMax,
    Failure? Function()? failure,
    Failure? Function()? transientFailure,
    int? Function()? scrollToTopEventId,
  }) {
    return MyPostListState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      failure: failure != null ? failure() : this.failure,
      transientFailure: transientFailure != null
          ? transientFailure()
          : this.transientFailure,
      scrollToTopEventId: scrollToTopEventId != null
          ? scrollToTopEventId()
          : this.scrollToTopEventId,
    );
  }
}
