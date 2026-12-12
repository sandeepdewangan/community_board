import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/utils.dart';
import 'package:domain/post.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/widgets/async_error_retry.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/comment_list_controller.dart';
import '../../controllers/comment_list_state.dart';
import '../../controllers/post_detail_controller.dart';
import '../../controllers/post_detail_state.dart';
import '../widgets/comment_list_view.dart';

class PostDetailPage extends ConsumerStatefulWidget {
  const new({super.key, required this.postId});

  final String postId;

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref
          .read(commentListControllerProvider(widget.postId).notifier)
          .fetchNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final postAsync = ref.watch(postDetailControllerProvider(widget.postId));
    final commentAsync = ref.watch(
      commentListControllerProvider(widget.postId),
    );
    ref.listen<AsyncValue<PostDetailState>>(
      postDetailControllerProvider(widget.postId),
      (previous, next) {
        final prevFailure = previous?.value?.transientFailure;
        final nextFailure = next.value?.transientFailure;
        final didFail = prevFailure == null && nextFailure != null;
        if (didFail) {
          if (!mounted) return;
          showErrorSnackbar(context, message: nextFailure.message);
          ref
              .read(postDetailControllerProvider(widget.postId).notifier)
              .consumeTransientFailure();
        }
      },
    );
    ref.listen<AsyncValue<CommentListState>>(
      commentListControllerProvider(widget.postId),
      (previous, next) {
        final prevFailure = previous?.value?.transientFailure;
        final nextFailure = next.value?.transientFailure;
        final didFail = prevFailure == null && nextFailure != null;
        if (didFail) {
          if (!mounted) return;
          showErrorSnackbar(context, message: nextFailure.message);
          ref
              .read(commentListControllerProvider(widget.postId).notifier)
              .consumeTransientFailure();
        }
      },
    );
    return postAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stackTrace) => AsyncErrorRetryScaffold(
        appBar: AppBar(title: const Text("Error")),
        message: presentationFailureMessage(error),
        onRetry: () =>
            ref.invalidate(postDetailControllerProvider(widget.postId)),
      ),
      data: (detail) {
        final post = detail.post;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              post.title,
              style: const TextStyle(fontSize: 18),
            ),
          ),
          body: _buildContent(
            context,
            detail: detail,
            commentAsync: commentAsync,
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required PostDetailState detail,
    required AsyncValue<CommentListState> commentAsync,
  }) {
    final post = detail.post;
    return RefreshIndicator(
      onRefresh: () async {
        await ref
            .read(postDetailControllerProvider(widget.postId).notifier)
            .refresh();
        await ref
            .read(commentListControllerProvider(widget.postId).notifier)
            .refresh();
      },

      child: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: _buildPostDetail(context, post),
          ),
          const SliverToBoxAdapter(
            child: Divider(
              height: 1,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: CommentListView(
              postId: widget.postId,
              asyncState: commentAsync,
              onRetry: () {
                ref.invalidate(commentListControllerProvider(widget.postId));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostDetail(BuildContext context, PostDisplay post) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () {
                  final currentUserId = ref
                      .read(authControllerProvider)
                      .user
                      ?.id;
                  if (currentUserId != post.authorId) {
                    context.pushNamed(
                      RouteNames.userDetail,
                      pathParameters: {'user_id': post.authorId},
                    );
                  }
                },
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.grey.shade300,
                  child: post.authorAvatarUrl == null
                      ? const Icon(Icons.person, size: 22, color: Colors.white)
                      : ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: post.authorAvatarUrl!,
                            placeholder: (context, url) =>
                                const CircularProgressIndicator(strokeWidth: 2),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error_outline, size: 22),
                            fit: BoxFit.cover,
                            width: 44,
                            height: 44,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.authorUsername),
                  Text(
                    DateFormat('dd-MM-yyyy HH:mm').format(post.postCreatedAt),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 12),
          if (post.imageUrl != null && post.imageUrl!.isEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: post.imageUrl!,
                placeholder: (context, url) => AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(color: Colors.grey.shade200),
                ),
                errorWidget: (context, url, error) =>
                    const Icon(Icons.image_not_supported_outlined),
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(width: 24),
          Text(post.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(width: 16),
          Text(
            post.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(width: 24),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: Icon(
                  post.currentUserLiked
                      ? Icons.thumb_up
                      : Icons.thumb_up_alt_outlined,
                  color: post.currentUserLiked
                      ? Theme.of(context).primaryColor
                      : null,
                ),
              ),
              Text(post.likesCount.toString()),
              const SizedBox(width: 16),
              const Icon(Icons.mode_comment_outlined, size: 24),
              const SizedBox(width: 12),
              Text(post.commentsCount.toString()),
            ],
          ),
        ],
      ),
    );
  }
}
