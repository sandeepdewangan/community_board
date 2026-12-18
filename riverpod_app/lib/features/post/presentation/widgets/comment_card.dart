import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/constants.dart';
import 'package:core/utils.dart';
import 'package:domain/post.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../mutations/post_detail_mutations.dart';

class CommentCard extends ConsumerWidget {
  const CommentCard({super.key, required this.postId, required this.comment});

  final String postId;
  final CommentDisplay comment;

  void _showEditCommentDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _EditCommentDialog(postId: postId, comment: comment),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authControllerProvider).user;
    final currentUserRole = currentUser?.role;

    final bool canEdit = currentUser?.id == comment.authorId;
    final bool canDelete = canEdit || (currentUserRole == Roles.admin);

    final deleteMutation = ref.watch(deleteCommentMutation(comment.id));
    final isDeleting = deleteMutation is MutationPending<void>;

    ref.listen<MutationState<void>>(deleteCommentMutation(comment.id), (
      previous,
      next,
    ) {
      if (next case MutationError<void>(error: final e)) {
        showErrorSnackbar(context, message: presentationFailureMessage(e));
      }
    });

    if (isDeleting) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              if (currentUser?.id != comment.authorId) {
                context.pushNamed(
                  RouteNames.userDetail,
                  pathParameters: {'userId': comment.authorId},
                );
              }
            },
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey.shade300,
              child: comment.authorAvatarUrl == null
                  ? const Icon(Icons.person, size: 18, color: Colors.white)
                  : ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: comment.authorAvatarUrl!,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(strokeWidth: 2),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error_outline, size: 18),
                        fit: BoxFit.cover,
                        width: 36,
                        height: 36,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.authorUsername,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MM-dd HH:mm').format(comment.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(comment.content),
              ],
            ),
          ),
          if (canEdit)
            IconButton(
              onPressed: () => _showEditCommentDialog(context),
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: 'Edit Comment',
            ),
          if (canDelete)
            IconButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirm Deletion'),
                    content: const Text(
                      'Are you sure you want to delete this comment?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );

                if (confirmed == true) {
                  await runDeleteComment(
                    ref: ref,
                    postId: postId,
                    commentId: comment.id,
                  );
                }
              },
              icon: const Icon(Icons.delete_outline, size: 20),
              tooltip: 'Delete Comment',
            ),
        ],
      ),
    );
  }
}

class _EditCommentDialog extends ConsumerStatefulWidget {
  const _EditCommentDialog({required this.postId, required this.comment});

  final String postId;
  final CommentDisplay comment;

  @override
  ConsumerState<_EditCommentDialog> createState() => __EditCommentDialogState();
}

class __EditCommentDialogState extends ConsumerState<_EditCommentDialog> {
  late final TextEditingController _textController;
  bool _isSaveEnabled = true;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.comment.content);
    _textController.addListener(_updateSaveButtonState);
  }

  void _updateSaveButtonState() {
    final isNotEmpty = _textController.text.trim().isNotEmpty;
    final isChanged = _textController.text != widget.comment.content;
    if (mounted) {
      setState(() {
        _isSaveEnabled = isNotEmpty && isChanged;
      });
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_updateSaveButtonState);
    _textController.dispose();
    super.dispose();
  }

  void _submit(bool isSubmitting) {
    if (!_isSaveEnabled || isSubmitting) return;

    final newContent = _textController.text.trim();

    runUpdateComment(
      ref: ref,
      postId: widget.postId,
      commentId: widget.comment.id,
      newContent: newContent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(updateCommentMutation(widget.comment.id));
    final isSubmitting = mutation is MutationPending<CommentDisplay>;

    ref.listen<MutationState<CommentDisplay>>(
      updateCommentMutation(widget.comment.id),
      (previous, next) {
        if (next case MutationError<CommentDisplay>(error: final e)) {
          showErrorSnackbar(context, message: presentationFailureMessage(e));
        }

        if (next is MutationSuccess<CommentDisplay> && mounted) {
          Navigator.of(context).pop();
        }
      },
    );

    return PopScope(
      canPop: !isSubmitting,
      child: AlertDialog(
        title: const Text('Edit Comment'),
        content: TextField(
          controller: _textController,
          autofocus: true,
          maxLines: null,
          enabled: isSubmitting != true,
        ),
        actions: [
          TextButton(
            onPressed: (isSubmitting == true)
                ? null
                : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: _isSaveEnabled && isSubmitting != true
                ? () => _submit(isSubmitting)
                : null,
            child: (isSubmitting == true)
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(),
                  )
                : const Text('Save'),
          ),
        ],
      ),
    );
  }
}
