// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'realtime_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(realtimeRemoteDataSource)
final realtimeRemoteDataSourceProvider = RealtimeRemoteDataSourceProvider._();

final class RealtimeRemoteDataSourceProvider
    extends
        $FunctionalProvider<
          RealtimeRemoteDataSource,
          RealtimeRemoteDataSource,
          RealtimeRemoteDataSource
        >
    with $Provider<RealtimeRemoteDataSource> {
  RealtimeRemoteDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'realtimeRemoteDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$realtimeRemoteDataSourceHash();

  @$internal
  @override
  $ProviderElement<RealtimeRemoteDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RealtimeRemoteDataSource create(Ref ref) {
    return realtimeRemoteDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RealtimeRemoteDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RealtimeRemoteDataSource>(value),
    );
  }
}

String _$realtimeRemoteDataSourceHash() =>
    r'87f5521a2828d23966791a3b578488a44cc39c5d';

@ProviderFor(realtimeRepository)
final realtimeRepositoryProvider = RealtimeRepositoryProvider._();

final class RealtimeRepositoryProvider
    extends
        $FunctionalProvider<
          RealtimeRepository,
          RealtimeRepository,
          RealtimeRepository
        >
    with $Provider<RealtimeRepository> {
  RealtimeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'realtimeRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$realtimeRepositoryHash();

  @$internal
  @override
  $ProviderElement<RealtimeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RealtimeRepository create(Ref ref) {
    return realtimeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RealtimeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RealtimeRepository>(value),
    );
  }
}

String _$realtimeRepositoryHash() =>
    r'80dfb27301f3f97fc988d0b6819f94143a9903de';

@ProviderFor(realtimeNewPostStream)
final realtimeNewPostStreamProvider = RealtimeNewPostStreamProvider._();

final class RealtimeNewPostStreamProvider
    extends
        $FunctionalProvider<
          AsyncValue<Either<Failure, PostDisplay>>,
          Either<Failure, PostDisplay>,
          Stream<Either<Failure, PostDisplay>>
        >
    with
        $FutureModifier<Either<Failure, PostDisplay>>,
        $StreamProvider<Either<Failure, PostDisplay>> {
  RealtimeNewPostStreamProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'realtimeNewPostStreamProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$realtimeNewPostStreamHash();

  @$internal
  @override
  $StreamProviderElement<Either<Failure, PostDisplay>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Either<Failure, PostDisplay>> create(Ref ref) {
    return realtimeNewPostStream(ref);
  }
}

String _$realtimeNewPostStreamHash() =>
    r'724111663f0f8eea6ac1f6d1bb8b7e19f7fec7f3';
