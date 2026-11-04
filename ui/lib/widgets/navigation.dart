import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

class NavigationActionItem {
  NavigationActionItem({
    required this.icon,
    this.activeIcon,
    this.tooltip,
    required this.page,
  });

  IconData icon;
  IconData? activeIcon;
  String? tooltip;
  Widget page;
}

class Navigation extends StatefulWidget {
  final List<NavigationActionItem> _items;
  final PageController _pageController;
  final double? iconSize;
  final double? width;

  const Navigation({
    super.key,
    required this._items,
    required this._pageController,
    this.iconSize,
    this.width,
  });

  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation>
    with SingleTickerProviderStateMixin {
  int? _lastTappedIndex;
  int _pulseToken = 0;

  ScrollPosition? _scrollPosition;
  late final AnimationController _scrollFactor;

  @override
  void initState() {
    super.initState();
    _scrollFactor = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncScrollListener());
  }

  @override
  void didUpdateWidget(covariant Navigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget._pageController != widget._pageController) {
      _detachScrollListener();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _syncScrollListener(),
      );
    }
  }

  void _syncScrollListener() {
    if (!mounted || !widget._pageController.hasClients) return;
    final position = widget._pageController.position;
    if (position == _scrollPosition) return;
    _detachScrollListener();
    _scrollPosition = position;
    position.isScrollingNotifier.addListener(_onScrollStateChanged);
  }

  void _detachScrollListener() {
    _scrollPosition?.isScrollingNotifier.removeListener(_onScrollStateChanged);
    _scrollPosition = null;
  }

  void _onScrollStateChanged() {
    if (!mounted) return;
    if (_scrollPosition?.isScrollingNotifier.value ?? false) {
      _scrollFactor.forward();
    } else {
      _scrollFactor.reverse();
    }
  }

  @override
  void dispose() {
    _detachScrollListener();
    _scrollFactor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final items = widget._items;
    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final tabWidth = widget.width ?? (constraints.maxWidth / items.length);
        final tabHeight = widget.width ?? tabWidth;
        final totalWidth = tabWidth * items.length;

        return SizedBox(
          width: widget.width != null ? totalWidth : constraints.maxWidth,
          height: tabHeight,
          child: AnimatedBuilder(
            animation: Listenable.merge([
              widget._pageController,
              _scrollFactor,
            ]),
            builder: (context, _) {
              final page = _resolvePage();
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildHighlight(page, tabWidth, tabHeight, colorScheme),
                  Row(
                    children: [
                      for (int i = 0; i < items.length; i++)
                        _buildAction(i, page, tabWidth, tabHeight, colorScheme),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  double _resolvePage() {
    final count = widget._items.length;
    final maxPage = (count - 1).toDouble();
    if (!widget._pageController.hasClients) {
      return widget._pageController.initialPage.toDouble().clamp(0.0, maxPage);
    }
    final raw =
        widget._pageController.page ??
        widget._pageController.initialPage.toDouble();
    return raw.clamp(0.0, maxPage);
  }

  Widget _buildHighlight(
    double page,
    double tabWidth,
    double tabHeight,
    ColorScheme colorScheme,
  ) {
    final count = widget._items.length;
    final fromIndex = page.floor().clamp(0, count - 1);
    final toIndex = (fromIndex + 1).clamp(0, count - 1);
    final t = (page - fromIndex).clamp(0.0, 1.0);

    double centerOf(int i) => i * tabWidth + tabWidth / 2;

    final center = lerpDouble(centerOf(fromIndex), centerOf(toIndex), t)!;
    const stretchFactor = 0.9;
    final maxStretch = 2 * math.min(t, 1 - t) * tabWidth;
    final desiredStretch = _scrollFactor.value * stretchFactor * tabWidth;
    final stretch = math.min(desiredStretch, maxStretch);

    final width = tabWidth + stretch;

    return Positioned(
      left: center - width / 2,
      top: 0,
      width: width,
      height: tabHeight,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: .zero,
          ),
        ),
      ),
    );
  }

  Widget _buildAction(
    int index,
    double page,
    double tabWidth,
    double tabHeight,
    ColorScheme colorScheme,
  ) {
    final item = widget._items[index];
    final isActive = page.round() == index;
    final iconColor = isActive ? colorScheme.onPrimary : colorScheme.onSurface;

    Widget button = Semantics(
      button: true,
      selected: isActive,
      label: item.tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _lastTappedIndex = index;
              _pulseToken++;
            });
            widget._pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeInOut,
            );
          },
          child: SizedBox(
            width: tabWidth,
            height: tabHeight,
            child: Center(child: _buildIcon(item, isActive, iconColor, index)),
          ),
        ),
      ),
    );

    if (item.tooltip != null && item.tooltip!.isNotEmpty) {
      button = Tooltip(message: item.tooltip!, child: button);
    }

    return button;
  }

  Widget _buildIcon(
    NavigationActionItem item,
    bool isActive,
    Color iconColor,
    int index,
  ) {
    final activeIconData = item.activeIcon ?? item.icon;
    final pulseToken = (isActive && _lastTappedIndex == index)
        ? _pulseToken
        : null;

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedOpacity(
          opacity: isActive ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: Icon(item.icon, size: widget.iconSize, color: iconColor),
        ),
        _ActivatingIcon(
          icon: activeIconData,
          isActive: isActive,
          pulseToken: pulseToken,
          size: widget.iconSize,
          color: iconColor,
        ),
      ],
    );
  }
}

class _ActivatingIcon extends StatefulWidget {
  final IconData icon;
  final bool isActive;
  final int? pulseToken;
  final double? size;
  final Color color;

  const _ActivatingIcon({
    required this.icon,
    required this.isActive,
    required this.color,
    this.pulseToken,
    this.size,
  });

  @override
  State<_ActivatingIcon> createState() => _ActivatingIconState();
}

class _ActivatingIconState extends State<_ActivatingIcon>
    with SingleTickerProviderStateMixin {
  late bool _entered;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _entered = widget.isActive;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.2,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_pulseController);
  }

  @override
  void didUpdateWidget(covariant _ActivatingIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _entered = true;
    }
    if (widget.pulseToken != null &&
        widget.pulseToken != oldWidget.pulseToken) {
      _pulseController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.isActive ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      onEnd: () {
        if (!widget.isActive && _entered) {
          setState(() => _entered = false);
        }
      },
      child: ScaleTransition(
        scale: _pulseScale,
        child: AnimatedRotation(
          turns: _entered ? 0.0 : -0.25,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: Icon(widget.icon, size: widget.size, color: widget.color),
        ),
      ),
    );
  }
}
