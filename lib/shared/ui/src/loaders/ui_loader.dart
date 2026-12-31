import 'package:material_ui/material_ui.dart';

class UILoader {
  const UILoader();

  Widget circular({double? size = 20, Color? color, double? strokeWidth}) {
    return Builder(
      builder: (context) {
        final c = Theme.of(context).colorScheme.surfaceContainerHighest;
        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
          
              color: color ?? c,
              strokeWidth: strokeWidth ?? 4,
              strokeCap: .round,
            ),
          ),
        );
      },
    );
  }
}
