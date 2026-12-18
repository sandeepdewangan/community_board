import 'package:data_supabase/post.dart';
import 'package:domain/post.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/providers/supabase_providers.dart';

part 'post_providers.g.dart';

//-------------------------------------------------------------
// Data sources / repositories (DI only)
// ------------------------------------------------------------

@riverpod
PostRemoteDataSource postRemoteDataSource(Ref ref) {
  return SupabasePostRemoteDataSource(
    supabaseClient: ref.watch(supabaseClientProvider),
  );
}

@riverpod
PostRepository postRepository(Ref ref) {
  return PostRepositoryImpl(
    postRemoteDataSource: ref.watch(postRemoteDataSourceProvider),
  );
}

// ------------------------------------------------------------
// UseCases (DI only)
// ------------------------------------------------------------

@riverpod
GetPostsUseCase getPostsUseCase(Ref ref) {
  return GetPostsUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
CreatePostUseCase createPostUseCase(Ref ref) {
  return CreatePostUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
UploadPostImageUseCase uploadPostImageUseCase(Ref ref) {
  return UploadPostImageUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
GetPostDetailUseCase getPostDetailUseCase(Ref ref) {
  return GetPostDetailUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
DeletePostUseCase deletePostUseCase(Ref ref) {
  return DeletePostUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
DeletePostFolderUseCase deletePostFolderUseCase(Ref ref) {
  return DeletePostFolderUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
UpdatePostUseCase updatePostUseCase(Ref ref) {
  return UpdatePostUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
GetCommentsUseCase getCommentsUseCase(Ref ref) {
  return GetCommentsUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
ToggleLikeUseCase toggleLikeUseCase(Ref ref) {
  return ToggleLikeUseCase(postRepository: ref.watch(postRepositoryProvider));
}

@riverpod
CreateCommentUseCase createCommentUseCase(Ref ref) {
  return CreateCommentUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
DeleteCommentUseCase deleteCommentUseCase(Ref ref) {
  return DeleteCommentUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
UpdateCommentUseCase updateCommentUseCase(Ref ref) {
  return UpdateCommentUseCase(
    postRepository: ref.watch(postRepositoryProvider),
  );
}

@riverpod
GetMyPostsUseCase getMyPostsUseCase(Ref ref) {
  return GetMyPostsUseCase(postRepository: ref.watch(postRepositoryProvider));
}
