// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(searchRemoteDataSource)
final searchRemoteDataSourceProvider = SearchRemoteDataSourceProvider._();

final class SearchRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          SearchRemoteDataSource,
          SearchRemoteDataSource,
          SearchRemoteDataSource
        >
    with $Provider<SearchRemoteDataSource> {
  SearchRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchRemoteDataSourceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<SearchRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchRemoteDataSource create(Ref ref) {
    return searchRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchRemoteDataSource>(value),
    );
  }
}

String _$searchRemoteDataSourceHash() =>
    r'bc79707fd019927eb999a32411c29efc465c1ce3';

@ProviderFor(searchRepository)
final searchRepositoryProvider = SearchRepositoryProvider._();

final class SearchRepositoryProvider
    extends
        $FunctionalProvider<
          SearchRepository,
          SearchRepository,
          SearchRepository
        >
    with $Provider<SearchRepository> {
  SearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchRepositoryHash();

  @$internal
  @override
  $ProviderElement<SearchRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SearchRepository create(Ref ref) {
    return searchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchRepository>(value),
    );
  }
}

String _$searchRepositoryHash() => r'b65785ba9ef1c8479d03e1f5b712e15458927e46';

@ProviderFor(searchUsersUseCase)
final searchUsersUseCaseProvider = SearchUsersUseCaseProvider._();

final class SearchUsersUseCaseProvider
    extends
        $FunctionalProvider<
          SearchUsersUseCase,
          SearchUsersUseCase,
          SearchUsersUseCase
        >
    with $Provider<SearchUsersUseCase> {
  SearchUsersUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchUsersUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchUsersUseCaseHash();

  @$internal
  @override
  $ProviderElement<SearchUsersUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchUsersUseCase create(Ref ref) {
    return searchUsersUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchUsersUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchUsersUseCase>(value),
    );
  }
}

String _$searchUsersUseCaseHash() =>
    r'5f3eaf688592057b7d645aeee09ecc17ed92d35b';

@ProviderFor(searchPostsUseCase)
final searchPostsUseCaseProvider = SearchPostsUseCaseProvider._();

final class SearchPostsUseCaseProvider
    extends
        $FunctionalProvider<
          SearchPostsUseCase,
          SearchPostsUseCase,
          SearchPostsUseCase
        >
    with $Provider<SearchPostsUseCase> {
  SearchPostsUseCaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'searchPostsUseCaseProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$searchPostsUseCaseHash();

  @$internal
  @override
  $ProviderElement<SearchPostsUseCase> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SearchPostsUseCase create(Ref ref) {
    return searchPostsUseCase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SearchPostsUseCase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SearchPostsUseCase>(value),
    );
  }
}

String _$searchPostsUseCaseHash() =>
    r'dcf4403c56d350c2663387ea364b3a1579e76094';
