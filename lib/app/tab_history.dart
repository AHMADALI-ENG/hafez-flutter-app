import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'routes.dart';

/// Which tabs the user came from, so Back walks them one by one:
/// Home -> Subs -> Calendar, then Back, Back returns Calendar -> Subs -> Home.
class TabHistory extends Notifier<List<int>> {
  static const int maxDepth = 20;

  @override
  List<int> build() => const <int>[];

  /// Call when moving from tab [from] to tab [to].
  void visit({required int from, required int to}) {
    if (from == to) return;
    // Going back to the tab we came from by tapping it: undo, do not stack.
    if (state.isNotEmpty && state.last == to) {
      state = state.sublist(0, state.length - 1);
      return;
    }
    final next = <int>[...state, from];
    state = next.length > maxDepth ? next.sublist(next.length - maxDepth) : next;
  }

  /// The previous tab, or null at the root of the app.
  int? back() {
    if (state.isEmpty) return null;
    final previous = state.last;
    state = state.sublist(0, state.length - 1);
    return previous;
  }
}

final tabHistoryProvider =
    NotifierProvider<TabHistory, List<int>>(TabHistory.new);

/// Back arrow for tab screens. Hidden on the first screen of the app (there is
/// nothing to go back to); otherwise it returns to the previous tab.
class TabBackButton extends ConsumerWidget {
  const TabBackButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(tabHistoryProvider).isEmpty) return const SizedBox.shrink();
    return IconButton(
      onPressed: () {
        final previous = ref.read(tabHistoryProvider.notifier).back();
        if (previous != null) context.go(AppRoutes.tabPaths[previous]);
      },
      icon: const Icon(Icons.arrow_back),
      tooltip: AppLocalizations.of(context).back,
    );
  }
}
