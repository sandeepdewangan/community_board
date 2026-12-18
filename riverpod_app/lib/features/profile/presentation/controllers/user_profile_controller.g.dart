// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(UserProfileController)
final userProfileControllerProvider = UserProfileControllerFamily._();

final class UserProfileControllerProvider
    extends $AsyncNotifierProvider<UserProfileController, UserEntity> {
  UserProfileControllerProvider._({
    required UserProfileControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'userProfileControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$userProfileControllerHash();

  @override
  String toString() {
    return r'userProfileControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  UserProfileController create() => UserProfileController();

  @override
  bool operator ==(Object other) {
    return other is UserProfileControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$userProfileControllerHash() =>
    r'd72b2e7da378abf3f6759e403c6dcd747f7594ec';

final class UserProfileControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          UserProfileController,
          AsyncValue<UserEntity>,
          UserEntity,
          FutureOr<UserEntity>,
          String
        > {
  UserProfileControllerFamily._()
    : super(
        retry: null,
        name: r'userProfileControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  UserProfileControllerProvider call(String userId) =>
      UserProfileControllerProvider._(argument: userId, from: this);

  @override
  String toString() => r'userProfileControllerProvider';
}

abstract class _$UserProfileController extends $AsyncNotifier<UserEntity> {
  late final _$args = ref.$arg as String;
  String get userId => _$args;

  FutureOr<UserEntity> build(String userId);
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
    return element.handleCreate(ref, () => build(_$args));
  }
}
