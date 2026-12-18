import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/utils.dart';
import 'package:domain/auth.dart';
import 'package:domain/profile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/widgets/async_error_retry.dart';
import '../controllers/my_profile_controller.dart';
import '../mutations/profile_mutations.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final _usernameController = TextEditingController();

  File? _selectedImage;
  String? _existingImageUrl;
  bool _imageWasRemoved = false;
  bool _didInitFromProfile = false;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final imagePicker = ImagePicker();

    try {
      final pickedFile = await imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
          _imageWasRemoved = false;
        });
      }
    } on PlatformException catch (e) {
      print('Failed to pick image: $e');
    } catch (e) {
      print('Unexpected error occurred: $e');
      if (!mounted) return;
      showErrorSnackbar(context, message: e.toString());
    }
  }

  void _submit() {
    setState(() {
      _autovalidateMode = AutovalidateMode.always;
    });

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final profile = ref.read(myProfileControllerProvider).value;
    if (profile == null) return;

    runUpdateProfile(
      ref: ref,
      params: UpdateProfileParams(
        userId: profile.id,
        originalAvatarUrl: profile.avatarUrl,
        username: _usernameController.text.trim(),
        newAvatarFile: _selectedImage,
        avatarWasRemoved: _imageWasRemoved,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncProfile = ref.watch(myProfileControllerProvider);
    final profileForMutation = asyncProfile.asData?.value;

    if (profileForMutation != null) {
      ref.listen<MutationState<UserEntity>>(
        updateProfileMutation(profileForMutation.id),
        (previous, next) {
          if (!mounted) return;
          if (next case MutationError<UserEntity>(error: final e)) {
            showErrorSnackbar(context, message: presentationFailureMessage(e));
            return;
          }
          if (next is MutationSuccess<UserEntity>) {
            if (context.canPop()) context.pop();
          }
        },
      );
    }

    if (!_didInitFromProfile) {
      final profile = asyncProfile.value;
      if (profile != null) {
        _usernameController.text = profile.username;
        _existingImageUrl = profile.avatarUrl;
        _didInitFromProfile = true;
      }
    }

    final isLoading =
        profileForMutation != null &&
        ref.watch(updateProfileMutation(profileForMutation.id))
            is MutationPending<UserEntity>;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: asyncProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AsyncErrorRetryCentered(
          message: presentationFailureMessage(error),
          onRetry: () => ref.invalidate(myProfileControllerProvider),
        ),
        data: (_) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildAvatar(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: isLoading ? null : _pickImage,
                        icon: const Icon(Icons.image),
                        label: const Text('Change'),
                      ),
                      TextButton.icon(
                        onPressed: isLoading
                            ? null
                            : () => setState(() {
                                _selectedImage = null;
                                _imageWasRemoved = true;
                              }),
                        icon: const Icon(Icons.delete),
                        label: const Text('Remove'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter username';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          )
                        : const Text('Save Changes'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar() {
    Widget imageWidget;

    if (_selectedImage != null) {
      imageWidget = Image.file(_selectedImage!, fit: BoxFit.cover);
    } else if (_existingImageUrl != null && !_imageWasRemoved) {
      imageWidget = CachedNetworkImage(
        imageUrl: _existingImageUrl!,
        fit: BoxFit.cover,
      );
    } else {
      imageWidget = const Icon(Icons.person, size: 60, color: Colors.grey);
    }

    return CircleAvatar(
      radius: 60,
      backgroundColor: Colors.grey.shade200,
      child: ClipOval(
        child: SizedBox.fromSize(
          size: const Size.fromRadius(60),
          child: imageWidget,
        ),
      ),
    );
  }
}
