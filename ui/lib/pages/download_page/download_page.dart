import 'package:material_ui/material_ui.dart';
import 'package:ui/pages/download_page/game/game_download.dart';

import '../../widgets/navigation.dart';

class DownloadPage extends StatefulWidget {
  const DownloadPage({super.key});

  @override
  State<StatefulWidget> createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  late final PageController _pageController = PageController();

  static final List<NavigationActionItem> _pageActions = [
    NavigationActionItem(
      icon: Icons.games_outlined,
      activeIcon: Icons.games,
      tooltip: '游戏',
      page: GameDownload(),
    ),
    NavigationActionItem(
      icon: Icons.extension_outlined,
      activeIcon: Icons.extension,
      tooltip: '模组',
      page: GameDownload(),
    ),
    NavigationActionItem(
      icon: Icons.view_in_ar_sharp,
      activeIcon: Icons.view_in_ar_sharp,
      tooltip: '整合包',
      page: GameDownload(),
    ),
    NavigationActionItem(
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_sharp,
      tooltip: '数据包',
      page: GameDownload(),
    ),
    NavigationActionItem(
      icon: Icons.image_outlined,
      activeIcon: Icons.image_sharp,
      tooltip: '资源包',
      page: GameDownload(),
    ),
    NavigationActionItem(
      icon: Icons.wb_sunny_outlined,
      activeIcon: Icons.wb_sunny_sharp,
      tooltip: '光影包',
      page: GameDownload(),
    ),
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          height: 36,
          alignment: .centerLeft,
          margin: const .only(top: 8, left: 8, right: 8),
          decoration: BoxDecoration(
            color: color.onPrimary,
            border: Border(
              bottom: BorderSide(
                color: color.surfaceContainerHigh.withAlpha(200),
                width: 0.5,
              ),
            ),
          ),
          child: Navigation(
            items: _pageActions,
            pageController: _pageController,
            iconSize: 20,
            width: 36,
          ),
        ),
        Expanded(
          child: PageView.builder(
            itemBuilder: (context, index) {
              return _pageActions[index].page;
            },
            controller: _pageController,
            itemCount: _pageActions.length,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
