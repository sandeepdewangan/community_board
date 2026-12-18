import 'package:domain/post.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/post_list_controller.dart';

final toggleLikeMutation = Mutation<void>();

Future<void> runToggleLike({
  required WidgetRef ref,
  required PostDisplay post,
}) async {
  await toggleLikeMutation(post.postId).run(ref, (tsx) async {
    await tsx.get(postListControllerProvider.notifier).toggleLike(post);
  });
}
