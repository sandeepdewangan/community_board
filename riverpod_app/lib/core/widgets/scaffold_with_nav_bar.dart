import 'package:core/errors.dart';
import 'package:core/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/post/presentation/controllers/post_list_controller.dart';
import '../providers/realtime_providers.dart';

class ScaffoldWithNavBar extends ConsumerWidget {
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(realtimeNewPostStreamProvider, (previous, next) {
      final either = next.value;
      if (either == null) return;
      final currentUserId = ref.read(authControllerProvider).user?.id;

      either.fold(
        (failure) {
          if (failure is! ConnectionFailure) return;
          showErrorSnackbar(
            context,
            message: 'Realtime Error: ${failure.message}',
          );
        },
        (newPost) {
          if (newPost.authorId == currentUserId) {
            return;
          }

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: const Text('New post arrived!'),
                action: SnackBarAction(
                  label: 'View',
                  onPressed: () {
                    final isOnPostTab = navigationShell.currentIndex == 0;
                    navigationShell.goBranch(0, initialLocation: isOnPostTab);

                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      await ref.read(postListControllerProvider.future);

                      ref
                          .read(postListControllerProvider.notifier)
                          .prependNewPost(newPost);
                      ref
                          .read(postListControllerProvider.notifier)
                          .requestScrollToTop();
                    });
                  },
                ),
              ),
            );
        },
      );
    });

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Post',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: navigationShell.currentIndex,
        onTap: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}
