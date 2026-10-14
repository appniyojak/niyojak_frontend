import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';

Widget marqueeNameCell(String name, {double? maxWidth, double? cellHeight, TextAlign? textAlign, TextStyle? style, AlignmentGeometry? alignment}) {
  final _maxWidth = maxWidth ?? 140.0;
  final _cellHeight = cellHeight ?? 20.0;
  final _style = style ?? TextStyle(fontWeight: FontWeight.w600, fontSize: 13);

  final tp = TextPainter(
    text: TextSpan(text: name, style: _style),
    maxLines: 1,
    textDirection: TextDirection.ltr,
  )..layout();

  final overflows = tp.width > _maxWidth;

  return SizedBox(
    width: _maxWidth,
    height: _cellHeight,
    child: overflows
        ? Marquee(
            text: name,
            style: _style,
            scrollAxis: Axis.horizontal,
            velocity: 27.0,
            blankSpace: 30.0,
            startAfter: const Duration(milliseconds: 300),
            pauseAfterRound: const Duration(seconds: 1),
            fadingEdgeStartFraction: 0.05,
            fadingEdgeEndFraction: 0.05,
          )
        : Align(
            alignment: alignment ?? Alignment.centerLeft,
            child: Text(name, textAlign: textAlign, style: _style, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
  );
}
