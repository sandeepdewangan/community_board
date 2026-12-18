// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_profile_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MyProfileController)
final myProfileControllerProvider = MyProfileControllerProvider._();

final class MyProfileControllerProvider
    extends $AsyncNotifierProvider<MyProfileController, UserEntity> {
  MyProfileControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myProfileControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myProfileControllerHash();

  @$internal
  @override
  MyProfileController create() => MyProfileController();
}

String _$myProfileControllerHash() =>
    r'fa445d110994faae152c6681b618d864553e5eed';

abstract class _$MyProfileController extends $AsyncNotifier<UserEntity> {
  FutureOr<UserEntity> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<UserEntity>, UserEntity>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UserEntity>, UserEntity>,
              AsyncValue<UserEntity>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
