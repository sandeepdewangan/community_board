// import 'package:core/errors.dart';
import 'package:domain/post.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:fpdart/fpdart.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../controllers/comment_list_controller.dart';
import '../controllers/post_detail_controller.dart';
import '../providers/post_providers.dart';

final postDetailToggleLikeMutation = Mutation<void>();
final deletePostMutation = Mutation<void>();
final createCommentMutation = Mutation<CommentDisplay>();
final deleteCommentMutation = Mutation<void>();
final updateCommentMutation = Mutation<CommentDisplay>();

Future<void> runPostDetailToggleLike({
  required WidgetRef ref,
  required PostDisplay post,
}) async {
  await postDetailToggleLikeMutation(post.postId).run(ref, (tsx) async {
    await tsx
        .get(postDetailControllerProvider(post.postId).notifier)
        .toggleLike(post);
  });
}

Future<void> runDeletePost({
  required WidgetRef ref,
  required PostDisplay post,
}) async {
  await deletePostMutation(post.postId).run(ref, (tsx) async {
    final useCase = tsx.get(deletePostUseCaseProvider);
    // final result = const Left(ServerFailure(message: 'Fail to delete post'));
    final result = await useCase(post.postId);

    await Future.delayed(const Duration(seconds: 1));

    result.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (_) {
        if (post.imageUrl != null) {
          tsx.get(deletePostFolderUseCaseProvider)(post.postId);
        }
        tsx
            .get(globalEventBusProvider)
            .add(PostDeletedDispatched(postId: post.postId));
      },
    );
  });
}

Future<void> runCreateComment({
  required WidgetRef ref,
  required String postId,
  required String content,
}) async {
  await createCommentMutation(postId).run(ref, (tsx) async {
    final useCase = tsx.get(createCommentUseCaseProvider);
    // final result = const Left(ServerFailure(message: 'Fail to create comment'));
    final result = await useCase(
      CreateCommentParams(postId: postId, content: content),
    );

    await Future.delayed(const Duration(seconds: 1));

    return await result.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (comment) async {
        tsx
            .get(commentListControllerProvider(postId).notifier)
            .prependComment(comment);
        final postRefresh = await tsx.get(getPostDetailUseCaseProvider)(postId);
        postRefresh.fold((_) {}, (updatedPost) {
          tsx
              .get(postDetailControllerProvider(postId).notifier)
              .applyUpdatedPost(updatedPost);
          tsx
              .get(globalEventBusProvider)
              .add(PostUpdatedDispatched(post: updatedPost));
        });
        return comment;
      },
    );
  });
}

Future<void> runDeleteComment({
  required WidgetRef ref,
  required String postId,
  required String commentId,
}) async {
  await deleteCommentMutation(commentId).run(ref, (tsx) async {
    final useCase = tsx.get(deleteCommentUseCaseProvider);
    // final result = const Left(ServerFailure(message: 'Fail to delete comment'));
    final result = await useCase(commentId);

    await Future.delayed(const Duration(seconds: 1));

    await result.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (_) async {
        final commentList = tsx.get(
          commentListControllerProvider(postId).notifier,
        );
        commentList.removeComment(commentId);
        await commentList.refillAfterDelete();
        final postRefresh = await tsx.get(getPostDetailUseCaseProvider)(postId);
        postRefresh.fold((_) {}, (updatedPost) {
          tsx
              .get(postDetailControllerProvider(postId).notifier)
              .applyUpdatedPost(updatedPost);
          tsx
              .get(globalEventBusProvider)
              .add(PostUpdatedDispatched(post: updatedPost));
        });
      },
    );
  });
}

Future<void> runUpdateComment({
  required WidgetRef ref,
  required String postId,
  required String commentId,
  required String newContent,
}) async {
  await updateCommentMutation(commentId).run(ref, (tsx) async {
    final useCase = tsx.get(updateCommentUseCaseProvider);
    // final result = const Left(ServerFailure(message: 'Fail to update comment'));
    final result = await useCase(
      UpdateCommentParams(commentId: commentId, newContent: newContent),
    );

    await Future.delayed(const Duration(seconds: 1));

    return await result.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (updated) async {
        tsx
            .get(commentListControllerProvider(postId).notifier)
            .replaceComment(updated);
        final postRefresh = await tsx.get(getPostDetailUseCaseProvider)(postId);
        postRefresh.fold((_) {}, (refreshedPost) {
          tsx
              .get(postDetailControllerProvider(postId).notifier)
              .applyUpdatedPost(refreshedPost);
          tsx
              .get(globalEventBusProvider)
              .add(PostUpdatedDispatched(post: refreshedPost));
        });
        return updated;
      },
    );
  });
}
