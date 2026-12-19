import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../store.dart';
import '../widgets/reel_card.dart';
import 'ic.dart';

/// فيد كامل الشاشة زي تيك توك — من غير الشريط السفلي، وفيه X بيرجّع كل حاجة زي ما كانت.
class FullscreenFeed extends StatefulWidget {
  final AppState app;
  final Map startPost;
  final dynamic tok;
  const FullscreenFeed({super.key, required this.app, required this.startPost, required this.tok});

  @override
  State<FullscreenFeed> createState() => _FullscreenFeedState();
}

class _FullscreenFeedState extends State<FullscreenFeed> {
  late final PageController _pc;
  late int _index;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    final list = widget.app.posts.whereType<Map>().toList();
    final i = list.indexWhere((p) => p['id'] == widget.startPost['id']);
    _index = i < 0 ? 0 : i;
    _pc = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pc.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posts = widget.app.posts.whereType<Map>().toList();
    final list = posts.isEmpty ? [widget.startPost] : posts;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pc,
            scrollDirection: Axis.vertical,
            itemCount: list.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (ctx, i) => ReelCard(
              post: Map<String, dynamic>.from(list[i]),
              app: widget.app,
              active: i == _index,
              tok: widget.tok,
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), shape: BoxShape.circle),
                  child: const Center(child: Wic(Ics.close, size: 16, color: Colors.white, stroke: 2.2)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
