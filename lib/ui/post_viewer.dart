import 'package:flutter/material.dart';

import '../design/tokens.dart';
import '../store.dart';
import '../widgets/reel_card.dart';

/// صفحة فيديو واحد — بتتفتح من الشبكة أو من الإشعارات.
class PostViewer extends StatelessWidget {
  final AppState app;
  final Map<String, dynamic> post;
  final Tok tok;
  const PostViewer({super.key, required this.app, required this.post, this.tok = tokGreen});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ReelCard(post: post, app: app, active: true, tok: tok),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 14,
            child: GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                child: const Center(child: Icon(Icons.arrow_forward, size: 18, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
