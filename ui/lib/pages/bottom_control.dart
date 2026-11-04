import 'package:material_ui/material_ui.dart';
import 'package:ui/pages/download_page/download_page.dart';
import 'package:ui/pages/other_page/other_page.dart';
import 'package:ui/pages/setting_page/setting_page.dart';
import 'package:ui/widgets/navigation.dart';

import 'dart:ui';

import '../assets.dart';
import 'home_page/home_page.dart';

class BottomControl extends StatefulWidget {
  const BottomControl({super.key});

  @override
  State<StatefulWidget> createState() => _BottomControlState();
}

class _BottomControlState extends State<BottomControl> {
  bool _isStart = false;
  late final PageController _pageController = PageController();

  static final List<NavigationActionItem> _pageActions = [
    NavigationActionItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      tooltip: '首页',
      page: HomePage(),
    ),
    NavigationActionItem(
      icon: Icons.download_outlined,
      activeIcon: Icons.download,
      tooltip: '下载',
      page: DownloadPage(),
    ),
    NavigationActionItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      tooltip: '设置',
      page: SettingPage(),
    ),
    NavigationActionItem(
      icon: Icons.apps,
      activeIcon: Icons.apps_outage,
      tooltip: '更多',
      page: OtherPage(),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            itemBuilder: (context, index) {
              return _pageActions[index].page;
            },
            controller: _pageController,
            itemCount: _pageActions.length,
          ),
        ),
        Container(
          height: 36,
          decoration: BoxDecoration(
            color: color.onPrimary,
            border: Border(
              top: BorderSide(
                color: color.surfaceContainerHigh.withAlpha(200),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              _buildCharacterCard(color, true),
              _buildGameCard(color, false),
              const Spacer(),
              Navigation(
                items: _pageActions,
                pageController: _pageController,
                width: 36,
                iconSize: 20,
              ),
              const VerticalDivider(
                width: 10,
                thickness: 2,
                endIndent: 8,
                indent: 8,
                radius: BorderRadius.all(Radius.zero),
              ),
              _buildMenuButton(color),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMenuButton(ColorScheme color) {
    return SizedBox(
      width: 36,
      height: 36,
      child: ElevatedButton(
        onPressed: () => setState(() => _isStart = !_isStart),
        style: IconButton.styleFrom(
          padding: EdgeInsets.zero,
          elevation: 0,
          backgroundColor: _isStart ? color.error : color.primary,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          reverseDuration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.4, end: 1.0).animate(animation),
                child: RotationTransition(
                  turns: Tween<double>(
                    begin: -0.25,
                    end: 0.0,
                  ).animate(animation),
                  child: child,
                ),
              ),
            );
          },
          child: _isStart
              ? Icon(
                  Icons.stop_sharp,
                  key: const ValueKey('stop'),
                  size: 20,
                  color: color.onPrimary,
                )
              : Icon(
                  Icons.arrow_right,
                  key: const ValueKey('play'),
                  size: 32,
                  color: color.onPrimary,
                ),
        ),
      ),
    );
  }

  Widget _buildCharacterCard(ColorScheme color, bool offline) {
    return _buildCardWidget(
      color,
      'Alex',
      '编辑账户',
      Assets.assets.imgs.alex.keyName,
      const Icon(Icons.switch_account_sharp, size: 18),
      () => {},
      offline,
    );
  }

  Widget _buildGameCard(ColorScheme color, bool notFound) {
    return _buildCardWidget(
      color,
      '26.3 NeoForge',
      '选择版本',
      Assets.assets.imgs.neoforged.keyName,
      const Icon(Icons.edit_outlined, size: 18),
      () => {},
      notFound,
    );
  }

  Widget _buildCardWidget(
    ColorScheme color,
    String title,
    String tooltip,
    String img,
    Icon icon,
    VoidCallback onPressed,
    bool offline,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 156,
          height: 36,
          child: Container(
            height: 36,
            padding: const .all(5),
            color: color.onPrimary,
            child: Row(
              children: [
                ColorFiltered(
                  colorFilter: offline
                      ? const .matrix(<double>[
                          0.2126,
                          0.7152,
                          0.0722,
                          0,
                          0,
                          0.2126,
                          0.7152,
                          0.0722,
                          0,
                          0,
                          0.2126,
                          0.7152,
                          0.0722,
                          0,
                          0,
                          0,
                          0,
                          0,
                          0.8,
                          0,
                        ])
                      : const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        ),
                  child: Image.asset(img, height: 36),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 36,
          width: 36,
          child: IconButton.filled(
            onPressed: onPressed,
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            tooltip: tooltip,
            icon: icon,
          ),
        ),
      ],
    );
  }
}
