import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../helpers/offline_data_api_repo.dart';
import '../helpers/static_data.dart' as Statics;

// enum DraftRecordSource { masterOnline, masterOffline, draft, newEntry }

extension DraftRecordSourceX on DraftRecordSource {
  String get label {
    switch (this) {
      case DraftRecordSource.masterOnline:
        return Statics.getLabel('OnlineLabel', returnKey: true);
      case DraftRecordSource.masterOffline:
        return Statics.getLabel('OfflineLabel', returnKey: true);
      case DraftRecordSource.draft:
        return Statics.getLabel('DraftLabel', returnKey: true);
      case DraftRecordSource.newEntry:
        return Statics.getLabel('NewLabel', returnKey: true);
    }
  }

  String get description {
    switch (this) {
      case DraftRecordSource.masterOnline:
        return Statics.getLabel('OnlineSubLabel', returnKey: true);
      case DraftRecordSource.masterOffline:
        return Statics.getLabel('OfflineSubLabel', returnKey: true);
      case DraftRecordSource.draft:
        return Statics.getLabel('DraftSubLabel', returnKey: true);
      case DraftRecordSource.newEntry:
        return Statics.getLabel('NewSubLabel', returnKey: true);
    }
  }

  IconData get icon {
    switch (this) {
      case DraftRecordSource.masterOnline:
        return Icons.cloud_done_outlined;
      case DraftRecordSource.masterOffline:
        return Icons.cloud_off_outlined;
      case DraftRecordSource.draft:
        return Icons.edit_note;
      case DraftRecordSource.newEntry:
        return Icons.add_circle_outline;
    }
  }

  Color get color {
    switch (this) {
      case DraftRecordSource.masterOnline:
        return Colors.green;
      case DraftRecordSource.masterOffline:
        return Colors.blueGrey;
      case DraftRecordSource.draft:
        return Colors.orange;
      case DraftRecordSource.newEntry:
        return Colors.blue;
    }
  }
}

class DraftRecordSourceBadge extends StatefulWidget {
  const DraftRecordSourceBadge({
    super.key,
    required this.source,
    // this.showForNewEntry = true,
  });

  final DraftRecordSource? source;

  // final bool showForNewEntry;

  @override
  State<DraftRecordSourceBadge> createState() => _DraftRecordSourceBadgeState();
}

class _DraftRecordSourceBadgeState extends State<DraftRecordSourceBadge> with WidgetsBindingObserver {
  final GlobalKey _badgeKey = GlobalKey();
  OverlayEntry? _entry;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);
  }

  // Rotation / window resize: close the tooltip instead of showing it misplaced.
  @override
  void didChangeMetrics() => _hide();

  void _toggle() => _entry == null ? _show() : _hide();

  void _show() {
    if (widget.source == null) return;
    final box = _badgeKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;

    final target = box.localToGlobal(Offset.zero) & box.size;

    _entry = OverlayEntry(
      builder: (_) => _SourceTooltip(
        source: widget.source!,
        target: target,
        onDismiss: _hide,
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_entry!);

    // Longer text stays visible longer (min 4s, +50ms per character).
    final ms = math.max(4000, 1500 + widget.source!.description.length * 50);
    _timer = Timer(Duration(milliseconds: ms.toInt()), _hide);
  }

  void _hide() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.source == null) {
      // if (widget.source == DraftRecordSource.newEntry && !widget.showForNewEntry) {
      return const SizedBox.shrink();
    }

    final color = widget.source!.color;

    return GestureDetector(
      onTap: _toggle,
      child: Container(
        key: _badgeKey,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white, // color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.5)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(widget.source!.icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              widget.source!.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceTooltip extends StatelessWidget {
  const _SourceTooltip({
    required this.source,
    required this.target,
    required this.onDismiss,
  });

  final DraftRecordSource source;
  final Rect target; // badge rect in global coordinates
  final VoidCallback onDismiss;

  static const double _arrowWidth = 16;
  static const double _arrowHeight = 8;
  static const double _gap = 4;
  static const double _margin = 12;
  static const double _maxBubbleWidth = 240;
  static const Color _bubbleColor = Color(0xFF2B2B2B);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final arrowTop = target.bottom + _gap;
    // 1px overlap so there is no visible seam between arrow and bubble.
    final bubbleTop = arrowTop + _arrowHeight - 1;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 150),
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: Stack(
        children: [
          // Tap anywhere outside to dismiss.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDismiss,
            ),
          ),

          // Arrow: always centered on the badge.
          Positioned(
            left: target.center.dx - _arrowWidth / 2,
            top: arrowTop,
            child: CustomPaint(
              size: const Size(_arrowWidth, _arrowHeight),
              painter: _ArrowPainter(_bubbleColor),
            ),
          ),

          // Bubble: sizes itself to the content, then gets positioned.
          Positioned.fill(
            child: CustomSingleChildLayout(
              delegate: _BubbleLayoutDelegate(
                centerX: target.center.dx,
                top: bubbleTop,
                margin: _margin,
                maxWidth: _maxBubbleWidth,
                bottomInset: media.viewPadding.bottom,
              ),
              child: GestureDetector(
                onTap: onDismiss,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _bubbleColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    // Scrolls only if the text is taller than the available space.
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(source.icon, size: 16, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                source.label,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            source.description,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BubbleLayoutDelegate extends SingleChildLayoutDelegate {
  _BubbleLayoutDelegate({
    required this.centerX,
    required this.top,
    required this.margin,
    required this.maxWidth,
    required this.bottomInset,
  });

  final double centerX;
  final double top;
  final double margin;
  final double maxWidth;
  final double bottomInset;

  // Tells the child how much room it may use (it can be smaller).
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final w = math.min(maxWidth, constraints.maxWidth - margin * 2);
    final h = math.max(
      0.0,
      constraints.maxHeight - top - margin - bottomInset,
    );
    return BoxConstraints(maxWidth: w, maxHeight: h);
  }

  // Now that the real size is known, center under the badge and clamp to screen.
  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = math.max(margin, size.width - childSize.width - margin);
    final left = (centerX - childSize.width / 2).clamp(margin, maxLeft).toDouble();
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(covariant _BubbleLayoutDelegate old) => old.centerX != centerX || old.top != top || old.margin != margin || old.maxWidth != maxWidth || old.bottomInset != bottomInset;
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) => old.color != color;
}
