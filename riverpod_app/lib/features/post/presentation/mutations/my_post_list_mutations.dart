import 'package:domain/post.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/my_post_list_controller.dart';

final myPostToggleLikeMutation = Mutation<void>();

Future<void> runMyPostToggleLike({
  required WidgetRef ref,
  required String userId,
  required PostDisplay post,
}) async {
  await myPostToggleLikeMutation(post.postId).run(ref, (tsx) async {
    await tsx
        .get(myPostListControllerProvider(userId).notifier)
        .toggleLike(post);
  });
}
