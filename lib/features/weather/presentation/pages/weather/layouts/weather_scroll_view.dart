import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/core.dart';
import 'weather_layout_metrics.dart';

/// Pull-to-refresh + scrolling + responsive page padding. iPhones get the iOS
/// pull-to-refresh (the spinner that appears as the content is pulled down);
/// Android keeps the Material circle.
class WeatherScrollView extends StatelessWidget {
  const WeatherScrollView({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (useIosStyle(context)) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverRefreshControl(onRefresh: onRefresh),
          SliverPadding(
            padding: context.layoutMetrics.pagePadding,
            sliver: SliverToBoxAdapter(child: child),
          ),
        ],
      );
    }
    return RefreshIndicator(
      color: Accent.coral,
      backgroundColor: Colors.white,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: context.layoutMetrics.pagePadding,
        child: child,
      ),
    );
  }
}
