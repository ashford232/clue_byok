import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

class UISkeleton {
  const UISkeleton();

  Widget box({double? width, double? height, double radius = 8}) {
    return Builder(
      builder: (context) {
        final color = Theme.of(context).colorScheme.surfaceContainerHighest;

        return Shimmer.fromColors(
          baseColor: color,
          highlightColor: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
      },
    );
  }

  Widget grid({int count = 6}) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (_, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: box(width: double.infinity, radius: 12)),
          const SizedBox(height: 8),
          box(width: 140, height: 14),
          const SizedBox(height: 6),
          box(width: 90, height: 12),
        ],
      ),
    );
  }

  Widget list({int count = 8, bool withLeading = true}) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (_, _) => Row(
        children: [
          if (withLeading == true) ...[
            box(width: 40, height: 40, radius: 12),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                box(width: double.infinity, height: 16),
                const SizedBox(height: 8),
                box(width: 100, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget reader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          box(width: 220, height: 28),
          const SizedBox(height: 24),
          box(width: double.infinity, height: 16),
          const SizedBox(height: 10),
          box(width: double.infinity, height: 16),
          const SizedBox(height: 10),
          box(width: double.infinity, height: 16),
          const SizedBox(height: 10),
          box(width: 260, height: 16),
        ],
      ),
    );
  }

  Widget account({int cardCount = 1}) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          Center(child: box(width: 112, height: 112, radius: 100)),

          const SizedBox(height: 24),

          // Name
          Center(
            child: Column(
              children: [
                box(width: 190, height: 28, radius: 8),
                const SizedBox(height: 10),
                box(width: 130, height: 14, radius: 6),
              ],
            ),
          ),

          const SizedBox(height: 36),

          // Account cards
          ...List.generate(
            cardCount,
            (index) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: box(width: double.infinity, height: 76, radius: 16),
            ),
          ),
        ],
      ),
    );
  }
}
