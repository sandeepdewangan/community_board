import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/presentation_failure_exception.dart';
import '../../../../core/widgets/async_error_retry.dart';
import '../../controllers/comment_list_state.dart';
import 'comment_card.dart';

class CommentListView extends StatelessWidget {
  const new({
    super.key,
    required this.postId,
    required this.asyncState,
    required this.onRetry,
  });

  final String postId;
  final AsyncValue<CommentListState> asyncState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return asyncState.when(
      loading: () => const SliverFillRemaining(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, err) => AsyncErrorRetrySliver(
        message: presentationFailureMessage(err),
        onRetry: onRetry,
      ),
      data: (state) {
        switch (state.status) {
          case CommentListStatus.initial:
            return const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            );
          case _:
            if (state.comments.isEmpty &&
                state.status != CommentListStatus.refreshing &&
                state.status != CommentListStatus.refilling &&
                state.status != CommentListStatus.fetchingNextPage) {
              return const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: 32,
                  ),
                  child: Center(
                    child: Text('No comments yet'),
                  ),
                ),
              );
            }
            final showRefreshBar = state.status == CommentListStatus.refreshing;
            final showFooterLoader =
                state.status == CommentListStatus.fetchingNextPage;
            final extraFooterSlot = !state.hasReachedMax;
            final headerCount = showRefreshBar ? 1 : 0;
            final itemCount =
                headerCount + state.comments.length + (extraFooterSlot ? 1 : 0);
            return SliverList.builder(
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (showRefreshBar && index == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                    ),
                  );
                }
                final commentIndex = index - headerCount;
                if (commentIndex < state.comments.length) {
                  return CommentCard(
                    postId: postId,
                    comment: state.comments[commentIndex],
                  );
                }
                return showFooterLoader
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : const SizedBox.shrink();
              },
            );
        }
      },
    );
  }
}
