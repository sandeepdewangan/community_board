import 'package:domain/post.dart';
import 'package:flutter_riverpod/experimental/mutation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/search_controller.dart';

final searchToggleLikeMutation = Mutation<void>();

Future<void> runSearchToggleLike({
  required WidgetRef ref,
  required PostDisplay post,
}) async {
  await searchToggleLikeMutation(post.postId).run(ref, (tsx) async {
    await tsx.get(searchControllerProvider.notifier).toggleLike(post);
  });
}
