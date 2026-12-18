// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(postRemoteDataSource)
final postRemoteDataSourceProvider = PostRemoteDataSourceProvider._();

final class PostRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          PostRemoteDataSource,
          PostRemoteDataSource,
          PostRemoteDataSource
        >
    with $Provider<PostRemoteDataSource> {
  PostRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'postRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$postRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<PostRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PostRemoteDataSource create(Ref ref) {
    return postRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PostRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PostRemoteDataSource>(value),
    );
  }
}

String _$postRemoteDataSourceHash() =>
    r'5340892914f0bee703c476fae02913f0a3e59b7e';

@ProviderFor(postRepository)
final postRepositoryProvider = PostRepositoryProvider._();

final class PostRepositoryProvider
    extends $FunctionalProvider<PostRepository, PostRepository, PostRepository>
    with $Provider<PostRepository> {
  PostRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'postRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$postRepositoryHash();

  @$internal
  @override
  $ProviderElement<PostRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PostRepository create(Ref ref) {
    return postRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PostRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PostRepository>(value),
    );
  }
}

String _$postRepositoryHash() => r'73718fb388a06845d5f75ce48eaba33022cb74dc';

@ProviderFor(getPostsUseCase)
final getPostsUseCaseProvider = GetPostsUseCaseProvider._();

final class GetPostsUseCaseProvider
    extends
        $FunctionalProvider<GetPostsUseCase, GetPostsUseCase, GetPostsUseCase>
    with $Provider<GetPostsUseCase> {
  GetPostsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getPostsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getPostsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetPostsUseCase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetPostsUseCase create(Ref ref) {
    return getPostsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetPostsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetPostsUseCase>(value),
    );
  }
}

String _$getPostsUseCaseHash() => r'be12e287cba87258548349c3d7693e984cc34544';

@ProviderFor(createPostUseCase)
final createPostUseCaseProvider = CreatePostUseCaseProvider._();

final class CreatePostUseCaseProvider
    extends
        $FunctionalProvider<
          CreatePostUseCase,
          CreatePostUseCase,
          CreatePostUseCase
        >
    with $Provider<CreatePostUseCase> {
  CreatePostUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createPostUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createPostUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreatePostUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreatePostUseCase create(Ref ref) {
    return createPostUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreatePostUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreatePostUseCase>(value),
    );
  }
}

String _$createPostUseCaseHash() => r'2fb815dca8947b12db808ec9abf514fe6e882c41';

@ProviderFor(uploadPostImageUseCase)
final uploadPostImageUseCaseProvider = UploadPostImageUseCaseProvider._();

final class UploadPostImageUseCaseProvider
    extends
        $FunctionalProvider<
          UploadPostImageUseCase,
          UploadPostImageUseCase,
          UploadPostImageUseCase
        >
    with $Provider<UploadPostImageUseCase> {
  UploadPostImageUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'uploadPostImageUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$uploadPostImageUseCaseHash();

  @$internal
  @override
  $ProviderElement<UploadPostImageUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UploadPostImageUseCase create(Ref ref) {
    return uploadPostImageUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UploadPostImageUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UploadPostImageUseCase>(value),
    );
  }
}

String _$uploadPostImageUseCaseHash() =>
    r'e192f5c45eef12cceadb2fc3fd441117e08a285e';

@ProviderFor(getPostDetailUseCase)
final getPostDetailUseCaseProvider = GetPostDetailUseCaseProvider._();

final class GetPostDetailUseCaseProvider
    extends
        $FunctionalProvider<
          GetPostDetailUseCase,
          GetPostDetailUseCase,
          GetPostDetailUseCase
        >
    with $Provider<GetPostDetailUseCase> {
  GetPostDetailUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getPostDetailUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getPostDetailUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetPostDetailUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetPostDetailUseCase create(Ref ref) {
    return getPostDetailUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetPostDetailUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetPostDetailUseCase>(value),
    );
  }
}

String _$getPostDetailUseCaseHash() =>
    r'd55c5d47664c8a19ea471f71fc484e36454489f0';

@ProviderFor(deletePostUseCase)
final deletePostUseCaseProvider = DeletePostUseCaseProvider._();

final class DeletePostUseCaseProvider
    extends
        $FunctionalProvider<
          DeletePostUseCase,
          DeletePostUseCase,
          DeletePostUseCase
        >
    with $Provider<DeletePostUseCase> {
  DeletePostUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deletePostUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deletePostUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeletePostUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeletePostUseCase create(Ref ref) {
    return deletePostUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeletePostUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeletePostUseCase>(value),
    );
  }
}

String _$deletePostUseCaseHash() => r'fbf5442b71ba38648c5fa33a882a050ad63d7adf';

@ProviderFor(deletePostFolderUseCase)
final deletePostFolderUseCaseProvider = DeletePostFolderUseCaseProvider._();

final class DeletePostFolderUseCaseProvider
    extends
        $FunctionalProvider<
          DeletePostFolderUseCase,
          DeletePostFolderUseCase,
          DeletePostFolderUseCase
        >
    with $Provider<DeletePostFolderUseCase> {
  DeletePostFolderUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deletePostFolderUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deletePostFolderUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeletePostFolderUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeletePostFolderUseCase create(Ref ref) {
    return deletePostFolderUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeletePostFolderUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeletePostFolderUseCase>(value),
    );
  }
}

String _$deletePostFolderUseCaseHash() =>
    r'b95ceff8addb08eab26d02749e56e94a41da8ae6';

@ProviderFor(updatePostUseCase)
final updatePostUseCaseProvider = UpdatePostUseCaseProvider._();

final class UpdatePostUseCaseProvider
    extends
        $FunctionalProvider<
          UpdatePostUseCase,
          UpdatePostUseCase,
          UpdatePostUseCase
        >
    with $Provider<UpdatePostUseCase> {
  UpdatePostUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updatePostUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updatePostUseCaseHash();

  @$internal
  @override
  $ProviderElement<UpdatePostUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdatePostUseCase create(Ref ref) {
    return updatePostUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdatePostUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdatePostUseCase>(value),
    );
  }
}

String _$updatePostUseCaseHash() => r'248a071a3fc6d4c3a270d96670e2f958a5cbfe35';

@ProviderFor(getCommentsUseCase)
final getCommentsUseCaseProvider = GetCommentsUseCaseProvider._();

final class GetCommentsUseCaseProvider
    extends
        $FunctionalProvider<
          GetCommentsUseCase,
          GetCommentsUseCase,
          GetCommentsUseCase
        >
    with $Provider<GetCommentsUseCase> {
  GetCommentsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getCommentsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getCommentsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetCommentsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetCommentsUseCase create(Ref ref) {
    return getCommentsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetCommentsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetCommentsUseCase>(value),
    );
  }
}

String _$getCommentsUseCaseHash() =>
    r'57966060f31c6c6e7e616de006f60432ffe97137';

@ProviderFor(toggleLikeUseCase)
final toggleLikeUseCaseProvider = ToggleLikeUseCaseProvider._();

final class ToggleLikeUseCaseProvider
    extends
        $FunctionalProvider<
          ToggleLikeUseCase,
          ToggleLikeUseCase,
          ToggleLikeUseCase
        >
    with $Provider<ToggleLikeUseCase> {
  ToggleLikeUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'toggleLikeUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$toggleLikeUseCaseHash();

  @$internal
  @override
  $ProviderElement<ToggleLikeUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ToggleLikeUseCase create(Ref ref) {
    return toggleLikeUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ToggleLikeUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ToggleLikeUseCase>(value),
    );
  }
}

String _$toggleLikeUseCaseHash() => r'7f684b0a9f75c75793a558efab651ccdef97eca1';

@ProviderFor(createCommentUseCase)
final createCommentUseCaseProvider = CreateCommentUseCaseProvider._();

final class CreateCommentUseCaseProvider
    extends
        $FunctionalProvider<
          CreateCommentUseCase,
          CreateCommentUseCase,
          CreateCommentUseCase
        >
    with $Provider<CreateCommentUseCase> {
  CreateCommentUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createCommentUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createCommentUseCaseHash();

  @$internal
  @override
  $ProviderElement<CreateCommentUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreateCommentUseCase create(Ref ref) {
    return createCommentUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreateCommentUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreateCommentUseCase>(value),
    );
  }
}

String _$createCommentUseCaseHash() =>
    r'33b9cd1380e2d50ddfc5f16766ac66080988976c';

@ProviderFor(deleteCommentUseCase)
final deleteCommentUseCaseProvider = DeleteCommentUseCaseProvider._();

final class DeleteCommentUseCaseProvider
    extends
        $FunctionalProvider<
          DeleteCommentUseCase,
          DeleteCommentUseCase,
          DeleteCommentUseCase
        >
    with $Provider<DeleteCommentUseCase> {
  DeleteCommentUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deleteCommentUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deleteCommentUseCaseHash();

  @$internal
  @override
  $ProviderElement<DeleteCommentUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeleteCommentUseCase create(Ref ref) {
    return deleteCommentUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeleteCommentUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeleteCommentUseCase>(value),
    );
  }
}

String _$deleteCommentUseCaseHash() =>
    r'e7b5e9034e8497e9826d5ccd3773d97adb838649';

@ProviderFor(updateCommentUseCase)
final updateCommentUseCaseProvider = UpdateCommentUseCaseProvider._();

final class UpdateCommentUseCaseProvider
    extends
        $FunctionalProvider<
          UpdateCommentUseCase,
          UpdateCommentUseCase,
          UpdateCommentUseCase
        >
    with $Provider<UpdateCommentUseCase> {
  UpdateCommentUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateCommentUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateCommentUseCaseHash();

  @$internal
  @override
  $ProviderElement<UpdateCommentUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UpdateCommentUseCase create(Ref ref) {
    return updateCommentUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateCommentUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateCommentUseCase>(value),
    );
  }
}

String _$updateCommentUseCaseHash() =>
    r'0c4d242dc2ad7dfd70dc81e7a82e253efc3d2486';

@ProviderFor(getMyPostsUseCase)
final getMyPostsUseCaseProvider = GetMyPostsUseCaseProvider._();

final class GetMyPostsUseCaseProvider
    extends
        $FunctionalProvider<
          GetMyPostsUseCase,
          GetMyPostsUseCase,
          GetMyPostsUseCase
        >
    with $Provider<GetMyPostsUseCase> {
  GetMyPostsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getMyPostsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getMyPostsUseCaseHash();

  @$internal
  @override
  $ProviderElement<GetMyPostsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetMyPostsUseCase create(Ref ref) {
    return getMyPostsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetMyPostsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetMyPostsUseCase>(value),
    );
  }
}

String _$getMyPostsUseCaseHash() => r'aec9b573da3887d12e075dd9fe5e1f57236b41a2';
