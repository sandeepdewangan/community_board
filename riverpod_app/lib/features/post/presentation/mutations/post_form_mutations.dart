import 'dart:io';

// import 'package:core/errors.dart';
import 'package:domain/post.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:fpdart/fpdart.dart';

import '../../../../core/bus/global_event.dart';
import '../../../../core/bus/global_event_bus_provider.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../controllers/post_detail_controller.dart';
import '../providers/post_providers.dart';

final createPostMutation = Mutation<PostDisplay>();
final updatePostMutation = Mutation<PostDisplay>();

Future<PostDisplay> runCreatePost({
  required WidgetRef ref,
  required String title,
  required String content,
  File? imageFile,
}) async {
  return await createPostMutation.run(ref, (tsx) async {
    final uploadPostImageUseCase = tsx.get(uploadPostImageUseCaseProvider);
    final createPostUseCase = tsx.get(createPostUseCaseProvider);

    String? postId;
    String? imageUrl;

    if (imageFile != null) {
      final uploadResult = await uploadPostImageUseCase(
        UploadPostImageParams(image: imageFile, postId: null),
      );
      uploadResult.fold(
        (failure) => throw PresentationFailureException(failure),
        (result) {
          postId = result.postId;
          imageUrl = result.imageUrl;
        },
      );
    }

    await Future.delayed(const Duration(seconds: 1));

    final createResult = await createPostUseCase(
      CreatePostParams(
        postId: postId,
        title: title,
        content: content,
        imageUrl: imageUrl,
      ),
    );

    return createResult.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (created) {
        tsx
            .get(globalEventBusProvider)
            .add(PostCreatedDispatched(post: created));
        return created;
      },
    );
  });
}

Future<PostDisplay> runUpdatePost({
  required WidgetRef ref,
  required PostDisplay originalPost,
  required String newTitle,
  required String newContent,
  File? newImageFile,
  required bool imageWasRemoved,
}) async {
  return await updatePostMutation(originalPost.postId).run(ref, (tsx) async {
    final useCase = tsx.get(updatePostUseCaseProvider);
    await Future.delayed(const Duration(seconds: 1));
    // final result = const Left(ServerFailure(message: 'Fail to update post'));
    final result = await useCase(
      UpdatePostParams(
        originalPost: originalPost,
        newTitle: newTitle,
        newContent: newContent,
        newImageFile: newImageFile,
        imageWasRemoved: imageWasRemoved,
      ),
    );

    return result.fold(
      (failure) {
        throw PresentationFailureException(failure);
      },
      (updated) {
        tsx
            .get(globalEventBusProvider)
            .add(PostUpdatedDispatched(post: updated));
        tsx
            .get(postDetailControllerProvider(updated.postId).notifier)
            .applyUpdatedPost(updated);
        return updated;
      },
    );
  });
}
