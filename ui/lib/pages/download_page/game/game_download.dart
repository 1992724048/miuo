import 'package:flutter/services.dart';
import 'package:flutter_smooth_wheel_scroll/flutter_smooth_wheel_scroll.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/assets.dart';

class GameDownload extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _GameDownloadState();
}

const _testData = [
  ('26.3', '2026-09-15 19:23'),
  ('26.2', '2026-06-16 20:03'),
  ('26.1.2', '2026-04-09 18:12'),
  ('26.1.1', '2026-04-01 17:06'),
  ('26.1', '2026-03-24 20:11'),
  ('1.21.11', '2025-12-09 20:23'),
  ('1.21.10', '2025-10-07 17:17'),
  ('1.21.9', '2025-09-30 19:58'),
  ('1.21.8', '2025-07-17 20:04'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
  ('1.21.7', '2025-06-30 17:32'),
];

class _GameDownloadState extends State<GameDownload> {
  final _controller = SmoothScrollController(
    motion: const WheelMotion.spring(
      duration: Duration(milliseconds: 300),
      bounce: 0.1,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    return _buildCards(color);
  }

  Widget _buildCards(ColorScheme color) {
    return Column(
      children: [
        Container(
          margin: const .fromLTRB(8, 0, 8, 0),
          color: color.surfaceContainerHigh,
          height: 40,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search_sharp),
                    suffixIcon: IconButton.filled(
                      icon: Icon(
                        Icons.send_and_archive_sharp,
                        color: color.surfaceContainerHighest,
                      ),
                      padding: EdgeInsets.zero,
                      iconSize: 20,
                      tooltip: '搜索版本',
                      onPressed: () {},
                      style: IconButton.styleFrom(
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                    ),
                    border: .none,
                    hintText: '请输入搜索内容',
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: _controller,
            itemCount: _testData.length,
            padding: const .only(top: 8),
            itemBuilder: (context, index) {
              return _StaggeredCard(
                index: index,
                child: Padding(
                  padding: const .only(right: 8, left: 8),
                  child: Column(
                    children: [
                      Container(
                        padding: const .all(5),
                        color: color.onPrimary,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 32,
                              height: 32,
                              child: Image.asset(
                                Assets.assets.imgs.javaEditionIcon.keyName,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _testData[index].$1,
                              style: TextStyle(fontWeight: .bold),
                            ),
                            const Spacer(),
                            const Icon(Icons.keyboard_arrow_up_sharp),
                          ],
                        ),
                      ),
                      Container(
                        color: color.surfaceContainerLow,
                        margin: const .only(bottom: 5),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time, size: 22),
                              const SizedBox(width: 8),
                              Text(_testData[index].$2),
                              const Spacer(),
                              IconButton.filled(
                                icon: const Icon(Icons.cloud_download),
                                padding: EdgeInsets.zero,
                                iconSize: 20,
                                tooltip: '下载游戏',
                                onPressed: () {},
                                style: IconButton.styleFrom(
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StaggeredCard extends StatefulWidget {
  const _StaggeredCard({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggeredCard> createState() => _StaggeredCardState();
}

class _StaggeredCardState extends State<_StaggeredCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  static const _staggerStep = Duration(milliseconds: 5);
  static const _maxStaggerIndex = 8;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fade = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(curved);
    _start();
  }

  Future<void> _start() async {
    final steps = widget.index.clamp(0, _maxStaggerIndex);
    await Future.delayed(_staggerStep * steps);
    if (!mounted) return;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
