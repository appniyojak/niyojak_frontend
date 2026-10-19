import 'package:flutter/material.dart';

import '../helpers/static_data.dart' as Statics;

class ExpandableSection extends StatefulWidget {
  final String legendString;
  final String? extraString;
  final double? fontsize;
  final VoidCallback? onIconPressed; // e.g. showNamesList(...) or redirctToList(...)
  final IconData? icon;
  final Widget child;
  final bool initiallyExpanded;
  final bool? isExpanded;
  final ValueChanged<bool>? onExpansionChanged;
  final TextStyle? titleStyle;
  final TextAlign textAlign;
  final Color? iconColor;
  final double? iconSize;
  final Color? arrowColor;

  const ExpandableSection({
    Key? key,
    required this.legendString,
    this.extraString,
    this.fontsize,
    this.onIconPressed,
    this.icon,
    required this.child,
    this.initiallyExpanded = false,
    this.isExpanded,
    this.onExpansionChanged,
    this.titleStyle,
    this.textAlign = TextAlign.center,
    this.iconColor,
    this.iconSize,
    this.arrowColor,
  }) : super(key: key);

  @override
  State<ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<ExpandableSection> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.isExpanded ?? widget.initiallyExpanded;
  }

  @override
  void didUpdateWidget(covariant ExpandableSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != null && widget.isExpanded != _expanded) {
      _expanded = widget.isExpanded!;
    } else if (oldWidget.initiallyExpanded != widget.initiallyExpanded && widget.isExpanded == null) {
      _expanded = widget.initiallyExpanded;
    }
  }

  void _toggleExpanded() {
    setState(() {
      _expanded = !_expanded;
      widget.onExpansionChanged?.call(_expanded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final effectiveExpanded = widget.isExpanded ?? _expanded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: _toggleExpanded,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.legendString == "" ? "" : Statics.getLabel(widget.legendString, returnKey: true),
                  textAlign: widget.textAlign,
                  style: widget.titleStyle ??
                      TextStyle(
                        color: Colors.purple,
                        fontSize: widget.fontsize == 0 || widget.fontsize == null ? 18 : widget.fontsize,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              // list icon stays visible in header regardless of expand state
              if (widget.onIconPressed != null)
                IconButton(
                  onPressed: widget.onIconPressed, // separate tap target, won't trigger expand/collapse
                  icon: Icon(
                    widget.icon ?? Icons.list_rounded,
                    color: widget.iconColor ?? Colors.purple,
                    size: widget.iconSize ?? 18,
                  ),
                ),
              AnimatedRotation(
                turns: effectiveExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.keyboard_arrow_down, color: widget.arrowColor ?? Colors.purple),
              ),
            ],
          ),
        ),
        const Divider(color: Colors.black),
        if (widget.extraString != null && widget.extraString != '')
          Wrap(children: [
            Text(
              widget.extraString!,
              textAlign: TextAlign.left,
              style: TextStyle(
                color: Colors.purple,
                fontSize: widget.fontsize == 0 || widget.fontsize == null ? 14 : widget.fontsize! - 4,
                fontWeight: FontWeight.w600,
              ),
            ),
          ]),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity, height: 0),
          secondChild: widget.child,
          crossFadeState: effectiveExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
          sizeCurve: Curves.easeInOut,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
