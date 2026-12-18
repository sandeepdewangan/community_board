// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_post_list_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MyPostListController)
final myPostListControllerProvider = MyPostListControllerFamily._();

final class MyPostListControllerProvider
    extends $AsyncNotifierProvider<MyPostListController, MyPostListState> {
  MyPostListControllerProvider._({
    required MyPostListControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myPostListControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myPostListControllerHash();

  @override
  String toString() {
    return r'myPostListControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  MyPostListController create() => MyPostListController();

  @override
  bool operator ==(Object other) {
    return other is MyPostListControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myPostListControllerHash() =>
    r'd47f7723420006ee184233b80630c5bb7adeda78';

final class MyPostListControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          MyPostListController,
          AsyncValue<MyPostListState>,
          MyPostListState,
          FutureOr<MyPostListState>,
          String
        > {
  MyPostListControllerFamily._()
    : super(
        retry: null,
        name: r'myPostListControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MyPostListControllerProvider call(String userId) =>
      MyPostListControllerProvider._(argument: userId, from: this);

  @override
  String toString() => r'myPostListControllerProvider';
}

abstract class _$MyPostListController extends $AsyncNotifier<MyPostListState> {
  late final _$args = ref.$arg as String;
  String get userId => _$args;

  FutureOr<MyPostListState> build(String userId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<MyPostListState>, MyPostListState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<MyPostListState>, MyPostListState>,
              AsyncValue<MyPostListState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
