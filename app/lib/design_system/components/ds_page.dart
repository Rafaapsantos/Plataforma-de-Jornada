import 'package:flutter/material.dart';

import '../tokens/ds_dimensions.dart';

class DsPage extends StatelessWidget {
  final Widget child;
  final Future<void> Function()? onRefresh;

  const DsPage({super.key, required this.child, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final scroll = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(DsSpacing.lg),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DsSizes.contentWidth),
          child: child,
        ),
      ),
    );
    return onRefresh == null
        ? scroll
        : RefreshIndicator(onRefresh: onRefresh!, child: scroll);
  }
}
