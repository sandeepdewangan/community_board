import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/router/route_constants.dart';
import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../post/presentation/widgets/post_card.dart';
import '../controllers/search_controller.dart';
import '../controllers/search_state.dart';
import '../mutations/search_mutations.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_tabListener);
    _searchController.addListener(_searchListener);
  }

  void _tabListener() {
    if (_tabController.indexIsChanging) {
      ref
          .read(searchControllerProvider.notifier)
          .setTabIndex(_tabController.index);
    }
  }

  void _searchListener() {
    ref
        .read(searchControllerProvider.notifier)
        .setQuery(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.removeListener(_searchListener);
    _tabController.removeListener(_tabListener);
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);
    final isLoading =
        state.status == SearchStatus.loadingUsers ||
        state.status == SearchStatus.loadingPosts;

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search users or posts...',
            border: InputBorder.none,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: _searchController.clear,
                    icon: const Icon(Icons.clear, size: 20),
                  )
                : null,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kTextTabBarHeight + 3),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Users'),
                  Tab(text: 'Posts'),
                ],
              ),
              SizedBox(
                height: 3,
                child: isLoading ? const LinearProgressIndicator() : null,
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserResultsTab(context, state),
          _buildPostResultsTab(context, state),
        ],
      ),
    );
  }

  Widget _buildUserResultsTab(BuildContext context, SearchState state) {
    if (state.status == SearchStatus.loadingUsers) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == SearchStatus.failure) {
      return Center(child: Text('Failed to search: ${state.failure?.message}'));
    }

    if (state.query.trim().isEmpty) {
      return const Center(child: Text('Search for users by their username.'));
    }

    if (state.users.isEmpty && state.status == SearchStatus.loaded) {
      return Center(child: Text('No users found for "${state.query}"'));
    }

    final currentUserId = ref.watch(authControllerProvider).user?.id;

    return ListView.builder(
      itemCount: state.users.length,
      itemBuilder: (itemContext, index) {
        final user = state.users[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage:
                (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                ? CachedNetworkImageProvider(user.avatarUrl!)
                : null,
            child: (user.avatarUrl == null || user.avatarUrl!.isEmpty)
                ? const Icon(Icons.person)
                : null,
          ),
          title: Text(user.username),
          onTap: () {
            if (currentUserId != user.id) {
              itemContext.pushNamed(
                RouteNames.userDetail,
                pathParameters: {'userId': user.id},
              );
            }
          },
        );
      },
    );
  }

  Widget _buildPostResultsTab(BuildContext context, SearchState state) {
    if (state.status == SearchStatus.loadingPosts) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == SearchStatus.failure) {
      return Center(child: Text('Failed to search: ${state.failure?.message}'));
    }

    final query = state.query.trim();

    if (query.isEmpty || query.length < 2) {
      return const Center(
        child: Text('Enter at least 2 characters to search for posts.'),
      );
    }

    if (state.posts.isEmpty && state.status == SearchStatus.loaded) {
      return Center(child: Text('No posts found for "${state.query}".'));
    }

    return ListView.builder(
      itemCount: state.posts.length,
      itemBuilder: (itemContext, index) {
        final post = state.posts[index];
        return PostCard(
          post: post,
          isToggleLikePending: ref.watch(
            searchToggleLikeMutation(post.postId),
          ) is MutationPending<void>,
          onToggleLike: () async {
            try {
              await runSearchToggleLike(ref: ref, post: post);
            } catch (error) {
              if (!context.mounted) return;
              showErrorSnackbar(
                context,
                message: presentationFailureMessage(error),
              );
            }
          },
        );
      },
    );
  }
}
