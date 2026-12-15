import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/names_data_model.dart';
import '../models/response_model/swayamsevak_nivas_sthan_count_model.dart';
import '../screens/home_screen/data_details_screen.dart';

/// Collapsible Swayamsevak / Shakti Vishleshan analytics card shown on HomeScreen.
class ShaktiVishleshanCard extends StatefulWidget {
  final SwayamsevakNivasSthanCountModel? data;
  final String? selectedGeoUnit;
  final bool isLoading;
  final VoidCallback? onRetry;
  final Widget? filterSection;

  const ShaktiVishleshanCard({
    super.key,
    required this.data,
    required this.selectedGeoUnit,
    this.isLoading = false,
    this.onRetry,
    this.filterSection,
  });

  @override
  State<ShaktiVishleshanCard> createState() => _ShaktiVishleshanCardState();
}

class _ShaktiVishleshanCardState extends State<ShaktiVishleshanCard> {
  bool _isExpanded = true;

  static String _fmt(int v) => NumberFormat.decimalPattern('en_IN').format(v);

  /// Computes integer percentages that sum cleanly to 100 when total > 0.
  static List<int> _roundedPercentages(List<int> values) {
    final sum = values.fold<int>(0, (a, b) => a + math.max(0, b));
    if (sum <= 0) return List.filled(values.length, 0);

    final raw = values.map((v) => math.max(0, v) * 100.0 / sum).toList();
    final floored = raw.map((e) => e.floor()).toList();
    int remainder = 100 - floored.fold<int>(0, (a, b) => a + b);

    final order = List.generate(values.length, (i) => i)..sort((a, b) => (raw[b] - floored[b]).compareTo(raw[a] - floored[a]));
    for (int i = 0; i < remainder; i++) {
      floored[order[i % order.length]]++;
    }
    return floored;
  }

  showNamesList({required String type}) async {
    setState(() {
      // isLoading = true;
      // errorMessage = null;
    });
    try {
      final req = {
        "AppUserID": int.tryParse(Statics.userDetails['userID'] ?? "0") ?? 0,
        "TargetGeoUnitID": int.tryParse((widget.selectedGeoUnit ?? 0).toString()),
        "type": type,
      };

      final response = await Statics.shaktiHomeScreenNamesData(req, context: context);

      if (response == null) {
        Statics.showToast(Statics.getLabel("NoDataFound"));
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DataDetailsScreen(infoName: type, groupedData: _getGroupedDataModels(response), from: "shakti"),
        ),
      );
      return;
    } catch (e) {
      print(e);
      return null;
    } finally {}
  }

  List<DataDetailsGroup> _getGroupedDataModels(List<DataDetails> response) {
    List<DataDetailsGroup> groupedList = [];

    for (var item in response) {
      // Check if this groupType already exists in our list
      int existingGroupIndex = groupedList.indexWhere((group) => group.groupType == item.type);

      if (existingGroupIndex == -1) {
        // If it doesn't exist, create a new group and add it to the list
        groupedList.add(DataDetailsGroup(groupType: item.type.toString(), items: [item]));
      } else {
        // If it does exist, add the item to the existing group's list
        groupedList[existingGroupIndex].items.add(item);
      }
    }

    return groupedList;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEEF2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.bar_chart_rounded,
                      color: Color(0xFF7E22CE),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      Statics.getLabel('shaktiVishleshan'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF6B7280),
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.filterSection != null) ...[
                    widget.filterSection!,
                    const SizedBox(height: 16),
                  ],
                  _buildBody(context),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (widget.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final d = widget.data;
    if (d == null) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Statics.getLabel('NoDataFound'),
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
            ),
            if (widget.onRetry != null) ...[
              const SizedBox(width: 10),
              TextButton.icon(
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(Statics.getLabel('refresh')),
              ),
            ],
          ],
        ),
      );
    }

    final swPcts = _roundedPercentages([d.hasDaayitva, d.noDaayitva]);
    final categoryMax = [
      d.sangatan,
      d.jagran,
      d.gatividhiAndAayaam,
      d.restall,
      1,
    ].reduce(math.max);
    final categoryDenominator = (categoryMax * 1.15).ceilToDouble();

    final joinPcts = _roundedPercentages([d.swayamsevakCnt, d.joinRssRestall, d.recordCreated]);
    final sajjanPcts = _roundedPercentages([d.sanstha, d.vaytkigat]);
    final prabhaviMax = math.max(math.max(d.total, d.anya), 1).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Total Swayamsevaks (Niyukt Karyakarta + Supta Shakti)
        _SectionBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCountRow(
                label: Statics.getLabel('swayamsevakinfo'),
                count: _fmt(d.totalSwayamsevaks),
                countSize: 18,
                onListPressed: () => showNamesList(type: "swayamsevakinfo"),
              ),
              const SizedBox(height: 12),
              _StackedPercentBar(
                segments: [
                  _BarSegmentData(
                    label: Statics.getLabel('niyuktKaryakartaLabel'),
                    count: d.hasDaayitva,
                    percent: swPcts[0],
                    color: const Color(0xFF1685E8),
                  ),
                  _BarSegmentData(
                    label: Statics.getLabel('suptaShaktiLabel'),
                    count: d.noDaayitva,
                    percent: swPcts[1],
                    color: const Color(0xFFF59E0B),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _LegendTile(
                      color: const Color(0xFF1685E8),
                      backgroundColor: const Color(0xFFF1F5FB),
                      label: Statics.getLabel('niyuktKaryakartaLabel'),
                      value: _fmt(d.hasDaayitva),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _LegendTile(
                      color: const Color(0xFFF59E0B),
                      backgroundColor: const Color(0xFFFFFBF0),
                      label: Statics.getLabel('suptaShaktiLabel'),
                      value: _fmt(d.noDaayitva),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2. Other Karyakarta Counts (Category Breakdown Bars)
        _SectionBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCountRow(
                label: Statics.getLabel('swayamsevakotheinfo'),
                onListPressed: () => showNamesList(type: "swayamsevakotheinfo"),
              ),
              const SizedBox(height: 14),
              _CategoryProgressRow(
                label: Statics.getLabel('sanghatanShreniKaryakarta'),
                count: d.sangatan,
                maxValue: categoryDenominator,
                color: const Color(0xFF0D74B8),
              ),
              const SizedBox(height: 16),
              _CategoryProgressRow(
                label: Statics.getLabel('jagranShreniKaryakarta'),
                count: d.jagran,
                maxValue: categoryDenominator,
                color: const Color(0xFFD97706),
              ),
              const SizedBox(height: 16),
              _CategoryProgressRow(
                label: Statics.getLabel('gatividhiAayaamKaryakarta'),
                count: d.gatividhiAndAayaam,
                maxValue: categoryDenominator,
                color: const Color(0xFF0D9488),
              ),
              const SizedBox(height: 16),
              _CategoryProgressRow(
                label: Statics.getLabel('vividhKshetraKaryakarta'),
                count: d.restall,
                maxValue: categoryDenominator,
                color: const Color(0xFFE11D48),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 3. Join RSS Breakdown
        _SectionBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCountRow(
                label: Statics.getLabel('swayamsevakrssinfo'),
                count: _fmt(d.totaljoinrss),
                onListPressed: () => showNamesList(type: "swayamsevakrssinfo"),
              ),
              const SizedBox(height: 12),
              _StackedPercentBar(
                segments: [
                  _BarSegmentData(
                    label: Statics.getLabel('swayamsevakTypeLabel'),
                    count: d.swayamsevakCnt,
                    percent: joinPcts[0],
                    color: const Color(0xFF10B981),
                  ),
                  _BarSegmentData(
                    label: Statics.getLabel('other'),
                    count: d.joinRssRestall,
                    percent: joinPcts[1],
                    color: const Color(0xFF6366F1),
                  ),
                  _BarSegmentData(
                    label: Statics.getLabel('asamparkitLabel'),
                    count: d.recordCreated,
                    percent: joinPcts[2],
                    color: const Color(0xFFF59E0B),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _DotLegend(
                    color: const Color(0xFF10B981),
                    label: '${Statics.getLabel('swayamsevakTypeLabel')}: ${_fmt(d.swayamsevakCnt)}',
                  ),
                  _DotLegend(
                    color: const Color(0xFF6366F1),
                    label: '${Statics.getLabel('other')}: ${_fmt(d.joinRssRestall)}',
                  ),
                  _DotLegend(
                    color: const Color(0xFFF59E0B),
                    label: '${Statics.getLabel('asamparkitLabel')}: ${_fmt(d.recordCreated)}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 4. Sajjan Shakti Breakdown
        _SectionBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderCountRow(
                label: Statics.getLabel('swayamsevaksajjaninfo'),
                count: _fmt(d.total),
                onListPressed: () => showNamesList(type: "swayamsevaksajjaninfo"),
              ),
              const SizedBox(height: 12),
              _StackedPercentBar(
                segments: [
                  _BarSegmentData(
                    label: Statics.getLabel('sanstha').trim(),
                    count: d.sanstha,
                    percent: sajjanPcts[0],
                    color: const Color(0xFF16A34A),
                  ),
                  _BarSegmentData(
                    label: Statics.getLabel('vyaktigatLabel'),
                    count: d.vaytkigat,
                    percent: sajjanPcts[1],
                    color: const Color(0xFF06B6D4),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _DotLegend(
                      color: const Color(0xFF16A34A),
                      label: '${Statics.getLabel('sanstha').trim()}: ${_fmt(d.sanstha)} (${sajjanPcts[0]}%)',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DotLegend(
                      color: const Color(0xFF06B6D4),
                      label: '${Statics.getLabel('vyaktigatLabel')}: ${_fmt(d.vaytkigat)} (${sajjanPcts[1]}%)',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 5. Prabhavi Shakti Bar
        _CategoryProgressRow(
          label: Statics.getLabel('swayamsevakanyainfo'),
          count: d.anya,
          maxValue: prabhaviMax,
          color: const Color(0xFF8B5CF6),
          onListPressed: () => showNamesList(type: "swayamsevakanyainfo"),
        ),
      ],
    );
  }
}

class _SectionBox extends StatelessWidget {
  final Widget child;

  const _SectionBox({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEAECEF)),
      ),
      child: child,
    );
  }
}

class _HeaderCountRow extends StatelessWidget {
  final String label;
  final String? count;
  final double countSize;
  final VoidCallback? onListPressed;

  const _HeaderCountRow({
    required this.label,
    this.count,
    this.countSize = 16.5,
    this.onListPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
        if (count != null)
          Text(
            count!,
            style: TextStyle(
              fontSize: countSize,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),
        if (onListPressed != null)
          InkWell(
            onTap: onListPressed,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.list_rounded,
                color: Color(0xFF7E22CE),
                size: 18,
              ),
            ),
          ),
      ],
    );
  }
}

class _BarSegmentData {
  final String label;
  final int count;
  final int percent;
  final Color color;

  const _BarSegmentData({
    required this.label,
    required this.count,
    required this.percent,
    required this.color,
  });
}

class _StackedPercentBar extends StatelessWidget {
  final List<_BarSegmentData> segments;

  const _StackedPercentBar({required this.segments});

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<int>(0, (s, e) => s + math.max(0, e.count));
    if (total <= 0) {
      return Container(
        height: 18,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(9),
        ),
      );
    }

    final nonZero = segments.where((s) => s.count > 0).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: SizedBox(
        height: 18,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Row(
              children: nonZero.map((seg) {
                final frac = seg.count / total;
                final px = constraints.maxWidth * frac;
                return Expanded(
                  flex: seg.count,
                  child: Tooltip(
                    message: '${seg.label}: ${NumberFormat.decimalPattern('en_IN').format(seg.count)} (${seg.percent}%)',
                    triggerMode: TooltipTriggerMode.tap,
                    preferBelow: false,
                    child: Container(
                      height: 18,
                      color: seg.color,
                      alignment: Alignment.center,
                      child: px >= 30
                          ? Text(
                              '${seg.percent}%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }
}

class _LegendTile extends StatelessWidget {
  final Color color;
  final Color backgroundColor;
  final String label;
  final String value;

  const _LegendTile({
    required this.color,
    required this.backgroundColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFECEEF2)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF374151),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  final Color color;
  final String label;

  const _DotLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryProgressRow extends StatelessWidget {
  final String label;
  final int count;
  final double maxValue;
  final Color color;
  final VoidCallback? onListPressed;

  const _CategoryProgressRow({
    required this.label,
    required this.count,
    required this.maxValue,
    required this.color,
    this.onListPressed,
  });

  @override
  Widget build(BuildContext context) {
    final safeMax = math.max(maxValue, count.toDouble());
    final fraction = safeMax <= 0 ? 0.0 : (count / safeMax).clamp(0.0, 1.0);
    final formatted = NumberFormat.decimalPattern('en_IN').format(count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF374151),
                ),
              ),
            ),
            Text(
              formatted,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            if (onListPressed != null)
              InkWell(
                onTap: onListPressed,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.list_rounded,
                    color: Color(0xFF7E22CE),
                    size: 18,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 9),
        Tooltip(
          message: '$label: $formatted',
          triggerMode: TooltipTriggerMode.tap,
          preferBelow: false,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.5),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 11,
              backgroundColor: const Color(0xFFECEFF4),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}
