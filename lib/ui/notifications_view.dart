import 'package:flutter/material.dart';

import 'ornament.dart';

import '../api.dart';
import '../design/tokens.dart';
import '../util.dart';
import 'ic.dart';

enum NotifKind { like, comment, save, follow }

class NotifItem {
  final NotifKind kind;
  final String name;
  final String handle;
  final String avatar;
  final String text; // نص التعليق
  final String thumb; // صورة الفيديو
  final Map<String, dynamic>? post;
  final int at;
  const NotifItem({
    required this.kind,
    this.name = '',
    this.handle = '',
    this.avatar = '',
    this.text = '',
    this.thumb = '',
    this.post,
    this.at = 0,
  });

  String get action => switch (kind) {
        NotifKind.like => 'أعجب بالفيديو الخاص بك',
        NotifKind.comment => 'علّق على الفيديو الخاص بك',
        NotifKind.save => 'قام بحفظ الفيديو الخاص بك',
        NotifKind.follow => 'تابعك',
      };
}

/// قائمة النشاط — كل سطر: صاحب الحركة، الحركة، ونص التعليق لو فيه، وجنبها صورة الفيديو.
class NotificationsView extends StatelessWidget {
  final Tok tok;
  final List<NotifItem> items;
  final bool loading;
  final String? error;
  final VoidCallback? onRetry;
  final List<Map> chats;
  final int unreadMessages;
  final void Function(Map chat)? onOpenChat;
  final VoidCallback? onOpenInbox;
  final VoidCallback? onMarkAll;
  final int notifUnread;
  final void Function(NotifItem)? onOpen;
  final void Function(NotifItem)? onFollowBack;
  const NotificationsView({
    super.key,
    required this.tok,
    required this.items,
    this.chats = const [],
    this.unreadMessages = 0,
    this.onOpenChat,
    this.onOpenInbox,
    this.onMarkAll,
    this.notifUnread = 0,
    this.loading = false,
    this.error,
    this.onRetry,
    this.onOpen,
    this.onFollowBack,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: tok.bg,
      child: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Text('الإشعارات', style: wt(17, color: tok.text, w: FontWeight.w600, h: 1.2)),
                const Spacer(),
                if (onMarkAll != null && items.isNotEmpty)
                  GestureDetector(
                    onTap: onMarkAll,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Text('الكل', style: wt(12, color: tok.green, w: FontWeight.w600)),
                    ),
                  ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onOpenInbox,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Center(child: Wic(Ics.comment, size: 21, color: tok.text)),
                        if (unreadMessages > 0)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              constraints: const BoxConstraints(minWidth: 15),
                              decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(9)),
                              child: Text(
                                unreadMessages > 99 ? '99+' : '$unreadMessages',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700, height: 1.3),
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
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _inbox() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: tok.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tok.hair),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
            child: Row(
              children: [
                Text('رسائل واردة', style: wt(12.5, color: tok.text, w: FontWeight.w700)),
                const Spacer(),
                if (unreadMessages > 0)
                  Text('$unreadMessages جديدة', style: wt(10.5, color: const Color(0xFFE53935), w: FontWeight.w600)),
              ],
            ),
          ),
          for (final c in chats.take(3))
            InkWell(
              onTap: onOpenChat == null ? null : () => onOpenChat!(c),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  children: [
                    _avatarOf((c['picture'] ?? '').toString()),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text((c['name'] ?? '').toString().isEmpty ? 'موهبة' : (c['name'] ?? '').toString(),
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: wt(12, color: tok.text, w: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text((c['text'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: wt(10.5, color: tok.muted)),
                        ],
                      ),
                    ),
                    if (((c['unread'] ?? 0) as num) > 0)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        constraints: const BoxConstraints(minWidth: 17),
                        decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(9)),
                        child: Text(
                          '${c['unread']}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 9.5, color: Colors.white, fontWeight: FontWeight.w700, height: 1.4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avatarOf(String pic) {
    final url = pic.isEmpty ? '' : (pic.startsWith('http') ? pic : kBase + pic);
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(shape: BoxShape.circle, color: tok.surface2),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? Center(child: Wic(Ics.person, size: 18, color: tok.muted))
          : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(child: Wic(Ics.person, size: 18, color: tok.muted))),
    );
  }

  Widget _body() {
    if (loading) {
      return Center(
        child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 1.6, color: tok.muted)),
      );
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error!, style: wt(12.5, color: tok.muted)),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: tok.surface2, borderRadius: BorderRadius.circular(10), border: Border.all(color: tok.line2)),
                child: Text('حاول تاني', style: wt(12, color: tok.text, w: FontWeight.w500)),
              ),
            ),
          ],
        ),
      );
    }
    if (items.isEmpty) {
      return Center(child: Text('لسه مفيش نشاط', style: wt(13, color: tok.dim)));
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(height: 1, thickness: 1, color: tok.hair, indent: 72, endIndent: 18),
      itemBuilder: (ctx, i) => _row(items[i]),
    );
  }

  Widget _row(NotifItem n) {
    final avatar = n.avatar.isEmpty ? '' : (n.avatar.startsWith('http') ? n.avatar : kBase + n.avatar);
    final thumb = n.thumb.isEmpty ? '' : (n.thumb.startsWith('http') ? n.thumb : kBase + n.thumb);
    return GestureDetector(
      onTap: () => onOpen?.call(n),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة صاحب الحركة
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(shape: BoxShape.circle, color: tok.surface2),
              clipBehavior: Clip.antiAlias,
              child: avatar.isEmpty
                  ? Center(
                      child: Text(
                        n.name.trim().isEmpty ? 'و' : String.fromCharCode(n.name.trim().runes.first),
                        style: wt(16, color: Colors.white, w: FontWeight.w600),
                      ),
                    )
                  : Image.network(avatar, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => OrnamentBox(tok: tok, icon: Wic(Ics.person, size: 16, color: tok.gold))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          n.name.isEmpty ? 'موهبة ورتّل' : n.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: wt(13.5, color: tok.text, w: FontWeight.w600, h: 1.25),
                        ),
                      ),
                      if (n.kind != NotifKind.follow) ...[
                        const SizedBox(width: 5),
                        const VerifiedSeal(size: 13),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    n.text.isNotEmpty ? n.text : n.action,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: n.text.isNotEmpty
                        ? wt(12.5, color: Colors.white.withValues(alpha: 0.86), h: 1.45)
                        : wt(12, color: tok.muted, h: 1.35),
                  ),
                  if (n.text.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(n.action, style: wt(11.5, color: tok.dim, h: 1.3)),
                  ],
                  if (n.at > 0) ...[
                    const SizedBox(height: 4),
                    Text(timeAgo(n.at), style: wt(11, color: tok.dim, h: 1.2)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (n.kind == NotifKind.follow)
              GestureDetector(
                onTap: () => onFollowBack?.call(n),
                child: Container(
                  height: 30,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: tok.green, borderRadius: BorderRadius.circular(9)),
                  child: Center(
                    child: Text('متابعة', style: wt(12, color: const Color(0xFF04150F), w: FontWeight.w600, h: 1.2)),
                  ),
                ),
              )
            else if (thumb.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 40,
                  height: 54,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(thumb, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => OrnamentBox(tok: tok, icon: Wic(Ics.reels, size: 16, color: tok.gold))),
                      const Center(child: Wic(Ics.play, size: 13, color: Colors.white)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
