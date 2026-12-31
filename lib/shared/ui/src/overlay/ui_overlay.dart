import 'dart:async';

import 'package:clue_byok/main.dart';
import 'package:material_ui/material_ui.dart';

enum UIOverlayType { success, error, warning, info }

class UIPopupMenuItem<T> {
  const UIPopupMenuItem({
    required this.label,
    required this.value,
    this.subtitle,
    this.leading,
    this.enabled = true,
    this.destructive = false,
    this.dividerAfter = false,
  });

  final String label;
  final String? subtitle;
  final T value;
  final Widget? leading;
  final bool enabled;
  final bool destructive;
  final bool dividerAfter;
}

class UIOverlay {
  const UIOverlay();

  static OverlayEntry? _entry;
  static OverlayEntry? _loadingEntry;
  static OverlayEntry? _menuEntry;
  static Completer<dynamic>? _menuCompleter;
  static int _loadingGeneration = 0;
  static final ValueNotifier<_LoadingPayload?> _loadingNotifier =
      ValueNotifier<_LoadingPayload?>(null);

  static bool get isLoading => _loadingEntry != null;
  static bool get isMenuOpen => _menuEntry != null;

  void show({
    required String title,
    String? message,
    UIOverlayType type = UIOverlayType.info,
    String? actionLabel,
    VoidCallback? onAction,
    Widget? leading,
    Duration duration = const Duration(seconds: 4),
  }) {
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    _entry?.remove();
    _entry = null;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _AppOverlay(
        title: title,
        message: message,
        type: type,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        additionalWidget: leading,
        onDismiss: () {
          if (identical(_entry, entry)) {
            _entry = null;
          }
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );

    _entry = entry;
    overlay.insert(entry);
  }

  void dismiss() {
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  /// Shows a modal loading overlay that blocks interaction until [hideLoading]
  /// is called. Safe to call again to update [message] / [title].
  void showLoading({
    String title = 'Loading...',
    String? message,
    Color? barrierColor,
  }) {
    final payload = _LoadingPayload(
      title: title,
      message: message,
      barrierColor: barrierColor,
    );
    _loadingNotifier.value = payload;

    if (_loadingEntry != null) return;

    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    final generation = ++_loadingGeneration;
    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) =>
          _LoadingOverlay(notifier: _loadingNotifier, generation: generation),
    );

    _loadingEntry = entry;
    overlay.insert(entry);
  }

  /// Updates the text of an active loading overlay without recreating it.
  void updateLoading({String? title, String? message}) {
    final current = _loadingNotifier.value;
    if (current == null || _loadingEntry == null) return;

    _loadingNotifier.value = _LoadingPayload(
      title: title ?? current.title,
      message: message ?? current.message,
      barrierColor: current.barrierColor,
    );
  }

  void hideLoading() {
    _loadingGeneration++;
    _loadingNotifier.value = null;

    final entry = _loadingEntry;
    _loadingEntry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  /// Runs [action] while keeping the loading overlay visible, guaranteed to
  /// hide it in `finally`.
  Future<T> runWithLoading<T>(
    Future<T> Function() action, {
    String title = 'Loading...',
    String? message,
  }) async {
    showLoading(title: title, message: message);
    try {
      return await action();
    } finally {
      hideLoading();
    }
  }

  /// Shows a popup menu anchored to [anchorContext] (or an explicit [anchorRect]).
  /// Resolves with the selected item's value, or `null` if dismissed.
  Future<T?> showMenu<T>({
    required List<UIPopupMenuItem<T>> items,
    BuildContext? anchorContext,
    required String title,
    String? subtitle,
    Rect? anchorRect,
    double minWidth = 180,
    double maxWidth = 280,
    double gap = 6,
    Color? barrierColor = Colors.transparent,
  }) {
    hideMenu();

    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null || items.isEmpty) {
      return Future.value(null);
    }

    final resolvedRect = anchorRect ?? _rectFromContext(anchorContext, overlay);
    final completer = Completer<T?>();
    _menuCompleter = completer;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _PopupMenuOverlay<T>(
        title: title,
        subtitle: subtitle,
        items: items,
        anchorRect: resolvedRect,
        minWidth: minWidth,
        maxWidth: maxWidth,

        gap: gap,
        barrierColor: barrierColor,
        onSelected: (value) {
          _closeMenu(value, entry);
        },
        onDismiss: () {
          _closeMenu(null, entry);
        },
      ),
    );

    _menuEntry = entry;
    overlay.insert(entry);

    return completer.future;
  }

  static void hideMenu() {
    final entry = _menuEntry;
    final completer = _menuCompleter;
    _menuEntry = null;
    _menuCompleter = null;

    if (entry != null && entry.mounted) {
      entry.remove();
    }
    if (completer != null && !completer.isCompleted) {
      completer.complete(null);
    }
  }

  static void _closeMenu<T>(T? value, OverlayEntry entry) {
    if (identical(_menuEntry, entry)) {
      _menuEntry = null;
    }
    if (entry.mounted) {
      entry.remove();
    }
    final completer = _menuCompleter;
    _menuCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(value);
    }
  }

  static Rect _rectFromContext(BuildContext? context, OverlayState overlay) {
    final box = context?.findRenderObject() as RenderBox?;
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (box == null ||
        !box.attached ||
        overlayBox == null ||
        !overlayBox.attached) {
      return Rect.fromLTWH(0, 0, 0, 0);
    }
    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlayBox);
    return topLeft & box.size;
  }
}

class _PopupMenuOverlay<T> extends StatefulWidget {
  const _PopupMenuOverlay({
    required this.items,
    required this.anchorRect,
    required this.minWidth,
    required this.maxWidth,
    required this.gap,

    required this.barrierColor,
    required this.onSelected,
    required this.onDismiss,
    required this.title,
    this.subtitle,
  });

  final List<UIPopupMenuItem<T>> items;
  final Rect anchorRect;
  final double minWidth;
  final double maxWidth;
  final double gap;
  final Color? barrierColor;
  final ValueChanged<T> onSelected;
  final VoidCallback onDismiss;
  final String title;
  final String? subtitle;

  @override
  State<_PopupMenuOverlay<T>> createState() => _PopupMenuOverlayState<T>();
}

class _PopupMenuOverlayState<T> extends State<_PopupMenuOverlay<T>> {
  bool _visible = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _visible = true);
      }
    });
  }

  Future<void> _dismissWith(T? value) async {
    if (_closing) return;
    _closing = true;
    setState(() => _visible = false);
    await Future.delayed(const Duration(milliseconds: 130));
    if (!mounted) return;
    if (value != null) {
      widget.onSelected(value);
    } else {
      widget.onDismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final media = MediaQuery.of(context);
    final safePadding = media.padding;
    final screenSize = media.size;

    final hasAnchor = widget.anchorRect.size != Size.zero;
    final estimatedHeight = widget.items
        .fold<double>(
          16,
          (sum, item) =>
              sum +
              (item.subtitle != null ? 58 : 44) +
              (item.dividerAfter ? 9 : 0),
        )
        .clamp(48.0, screenSize.height * 0.6);

    final menuWidth = widget.maxWidth.clamp(
      widget.minWidth,
      (screenSize.width - safePadding.horizontal - 24).clamp(
        120.0,
        widget.maxWidth,
      ),
    );

    final double left;
    if (!hasAnchor) {
      left = (screenSize.width - menuWidth) / 2;
    } else {
      final preferredLeft = widget.anchorRect.right - menuWidth;
      left = preferredLeft.clamp(
        safePadding.left + 12,
        screenSize.width - safePadding.right - menuWidth - 12,
      );
    }

    final bool openUpward;
    final double top;
    if (!hasAnchor) {
      openUpward = false;
      top = (screenSize.height - estimatedHeight) / 2;
    } else {
      final belowTop = widget.anchorRect.bottom + widget.gap;
      final spaceBelow = screenSize.height - safePadding.bottom - belowTop - 12;
      final spaceAbove =
          widget.anchorRect.top - widget.gap - safePadding.top - 12;

      if (spaceBelow < estimatedHeight && spaceAbove > spaceBelow) {
        openUpward = true;
        top = (widget.anchorRect.top - widget.gap - estimatedHeight).clamp(
          safePadding.top + 12,
          screenSize.height - safePadding.bottom - estimatedHeight - 12,
        );
      } else {
        openUpward = false;
        top = belowTop.clamp(
          safePadding.top + 12,
          screenSize.height - safePadding.bottom - estimatedHeight - 12,
        );
      }
    }

    return Stack(
      children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _dismissWith(null),
            child: ColoredBox(color: widget.barrierColor ?? Colors.transparent),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          child: AnimatedScale(
            scale: _visible ? 1 : 0.94,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            alignment: openUpward ? Alignment.bottomRight : Alignment.topRight,
            child: AnimatedOpacity(
              opacity: _visible ? 1 : 0,
              duration: const Duration(milliseconds: 120),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minWidth,
                    maxWidth: menuWidth,
                    maxHeight: screenSize.height * 0.6,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.outlineVariant.withValues(alpha: 0.45),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.title.isNotEmpty) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  10,
                                  14,
                                  12,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.title,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if (widget.subtitle != null) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        widget.subtitle!,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (widget.items.isNotEmpty)
                                Divider(
                                  height: 1,
                                  indent: 12,
                                  endIndent: 12,
                                  color: colors.outline,
                                ),
                            ],
                            for (final item in widget.items) ...[
                              _PopupMenuRow<T>(
                                item: item,
                                onTap: () => _dismissWith(item.value),
                              ),
                              if (item.dividerAfter)
                                Divider(
                                  height: 9,
                                  thickness: 1,
                                  indent: 12,
                                  endIndent: 12,
                                  color: colors.outline,
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PopupMenuRow<T> extends StatelessWidget {
  const _PopupMenuRow({required this.item, required this.onTap});

  final UIPopupMenuItem<T> item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final primaryColor = !item.enabled
        ? colors.onSurface.withValues(alpha: 0.38)
        : item.destructive
        ? colors.error
        : colors.onSurface;

    return InkWell(
      onTap: item.enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            if (item.leading != null) ...[
              item.leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (item.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant.withValues(
                          alpha: item.enabled ? 0.9 : 0.45,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingPayload {
  const _LoadingPayload({required this.title, this.message, this.barrierColor});

  final String title;
  final String? message;
  final Color? barrierColor;
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay({required this.notifier, required this.generation});

  final ValueNotifier<_LoadingPayload?> notifier;
  final int generation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ValueListenableBuilder<_LoadingPayload?>(
      valueListenable: notifier,
      builder: (context, payload, _) {
        if (payload == null || generation != UIOverlay._loadingGeneration) {
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            ModalBarrier(
              dismissible: false,
              color:
                  payload.barrierColor ?? Colors.black.withValues(alpha: 0.45),
            ),
            Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 180,
                    maxWidth: 320,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        payload.title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (payload.message != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          payload.message!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AppOverlay extends StatefulWidget {
  const _AppOverlay({
    required this.title,
    this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
    this.additionalWidget,
  });

  final String title;
  final String? message;
  final UIOverlayType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;
  final Widget? additionalWidget;

  @override
  State<_AppOverlay> createState() => _AppOverlayState();
}

class _AppOverlayState extends State<_AppOverlay> {
  Timer? _timer;
  bool _visible = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _visible = true);
      }
    });

    if (widget.duration > Duration.zero) {
      _timer = Timer(widget.duration, _hide);
    }
  }

  void _hide() {
    if (_closing || !mounted) return;

    _closing = true;
    _timer?.cancel();

    setState(() => _visible = false);

    Future.delayed(const Duration(milliseconds: 220), () {
      widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color _accentColor(ColorScheme colors) {
    switch (widget.type) {
      case UIOverlayType.success:
        return Colors.greenAccent.shade400;
      case UIOverlayType.error:
        return colors.errorContainer;
      case UIOverlayType.warning:
        return Colors.amberAccent;
      case UIOverlayType.info:
        return colors.inversePrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final accent = _accentColor(colors);

    return Positioned(
      bottom: keyboardHeight + 20,
      right: 12,
      left: 12,
      child: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _hide,
            child: AnimatedSlide(
              offset: _visible ? Offset.zero : const Offset(0.08, 0),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: _visible ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 380,
                      minWidth: 300,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.onSurface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (widget.additionalWidget != null) ...[
                                  widget.additionalWidget!,
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              color: colors.surface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      if (widget.message != null) ...[
                                        const SizedBox(height: 5),
                                        Text(
                                          widget.message!,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: colors.surface
                                                    .withValues(alpha: 0.85),
                                                height: 1.4,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (widget.actionLabel != null) ...[
                              const SizedBox(height: 14),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton.tonal(
                                  onPressed: widget.onAction == null
                                      ? null
                                      : () {
                                          _hide();
                                          widget.onAction!();
                                        },
                                  child: Text(widget.actionLabel!),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
