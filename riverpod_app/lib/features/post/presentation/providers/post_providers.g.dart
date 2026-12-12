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
          PostRemoteDatasource,
          PostRemoteDatasource,
          PostRemoteDatasource
        >
    with $Provider<PostRemoteDatasource> {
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
  $ProviderElement<PostRemoteDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PostRemoteDatasource create(Ref ref) {
    return postRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PostRemoteDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PostRemoteDatasource>(value),
    );
  }
}

String _$postRemoteDataSourceHash() =>
    r'd7a58caa4c778832dcee962af1cb6bffaf77cd30';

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

String _$postRepositoryHash() => r'32c85f5ccfbfa34ddd587f998188f5f850b115f3';

@ProviderFor(getPostUsecase)
final getPostUsecaseProvider = GetPostUsecaseProvider._();

final class GetPostUsecaseProvider
    extends
        $FunctionalProvider<GetPostsUsecase, GetPostsUsecase, GetPostsUsecase>
    with $Provider<GetPostsUsecase> {
  GetPostUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getPostUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getPostUsecaseHash();

  @$internal
  @override
  $ProviderElement<GetPostsUsecase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetPostsUsecase create(Ref ref) {
    return getPostUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetPostsUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetPostsUsecase>(value),
    );
  }
}

String _$getPostUsecaseHash() => r'4674bd6258451763277c0328f936f1c1c737b982';

@ProviderFor(createPostUsecase)
final createPostUsecaseProvider = CreatePostUsecaseProvider._();

final class CreatePostUsecaseProvider
    extends
        $FunctionalProvider<
          CreatePostUsecase,
          CreatePostUsecase,
          CreatePostUsecase
        >
    with $Provider<CreatePostUsecase> {
  CreatePostUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'createPostUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$createPostUsecaseHash();

  @$internal
  @override
  $ProviderElement<CreatePostUsecase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CreatePostUsecase create(Ref ref) {
    return createPostUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CreatePostUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CreatePostUsecase>(value),
    );
  }
}

String _$createPostUsecaseHash() => r'b44472d17b5afd0e0cbb0c6b8df44a39faed4bf9';

@ProviderFor(uploadPostImageUsecase)
final uploadPostImageUsecaseProvider = UploadPostImageUsecaseProvider._();

final class UploadPostImageUsecaseProvider
    extends
        $FunctionalProvider<
          UploadPostImageUsecase,
          UploadPostImageUsecase,
          UploadPostImageUsecase
        >
    with $Provider<UploadPostImageUsecase> {
  UploadPostImageUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'uploadPostImageUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$uploadPostImageUsecaseHash();

  @$internal
  @override
  $ProviderElement<UploadPostImageUsecase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UploadPostImageUsecase create(Ref ref) {
    return uploadPostImageUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UploadPostImageUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UploadPostImageUsecase>(value),
    );
  }
}

String _$uploadPostImageUsecaseHash() =>
    r'73fd68f148340d4904386f521e2cdd9b853b7431';

@ProviderFor(getPostDetailUsecase)
final getPostDetailUsecaseProvider = GetPostDetailUsecaseProvider._();

final class GetPostDetailUsecaseProvider
    extends
        $FunctionalProvider<
          GetPostDetailUsecase,
          GetPostDetailUsecase,
          GetPostDetailUsecase
        >
    with $Provider<GetPostDetailUsecase> {
  GetPostDetailUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getPostDetailUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getPostDetailUsecaseHash();

  @$internal
  @override
  $ProviderElement<GetPostDetailUsecase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetPostDetailUsecase create(Ref ref) {
    return getPostDetailUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetPostDetailUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetPostDetailUsecase>(value),
    );
  }
}

String _$getPostDetailUsecaseHash() =>
    r'9a5782b58d84850932ad65c5c8836abb93aafcbe';

@ProviderFor(getCommentsUsecase)
final getCommentsUsecaseProvider = GetCommentsUsecaseProvider._();

final class GetCommentsUsecaseProvider
    extends
        $FunctionalProvider<
          GetCommentsUsecase,
          GetCommentsUsecase,
          GetCommentsUsecase
        >
    with $Provider<GetCommentsUsecase> {
  GetCommentsUsecaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getCommentsUsecaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getCommentsUsecaseHash();

  @$internal
  @override
  $ProviderElement<GetCommentsUsecase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  GetCommentsUsecase create(Ref ref) {
    return getCommentsUsecase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetCommentsUsecase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetCommentsUsecase>(value),
    );
  }
}

String _$getCommentsUsecaseHash() =>
    r'c90ef7419cd513afaef628746c0e390aa75264d6';
