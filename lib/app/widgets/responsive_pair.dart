import 'package:flutter/material.dart';
import 'package:kt_prod_kt_docs/core/values/app_constants.dart';

/// Stacks two sections on phones and when their container is narrow.
class ResponsivePair extends StatelessWidget {
  const ResponsivePair({super.key, required this.first, required this.second})
    : firstFlex = 1,
      secondFlex = null,
      minInlineWidth = AppConstants.tabletBreakpoint;

  const ResponsivePair.fields({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
  }) : minInlineWidth = AppConstants.minInlineFieldWidth;

  final Widget first;
  final Widget second;
  final int firstFlex;
  final int? secondFlex;
  final double minInlineWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isPhone =
            MediaQuery.sizeOf(context).width < AppConstants.tabletBreakpoint;
        if (isPhone || constraints.maxWidth < minInlineWidth) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: AppConstants.paddingMedium),
              second,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: firstFlex, child: first),
            const SizedBox(width: AppConstants.paddingMedium),
            if (secondFlex case final flex?)
              Expanded(flex: flex, child: second)
            else
              second,
          ],
        );
      },
    );
  }
}
