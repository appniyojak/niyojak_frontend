// lib/widgets/predictive_save_button.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../helpers/static_data.dart' as Statics;
import '../helpers/updated_proj_structure/network_provider.dart';

class PredictiveSaveButton extends StatelessWidget {
  const PredictiveSaveButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.readOnly = false,
    this.isDraftCapable = true,
    this.onlineLabel,
    this.draftLabel,
  });

  final VoidCallback? onPressed;
  final bool isLoading;
  final bool readOnly;

  /// Set to true for Vrutta forms that support SQLite draft saving.
  /// Set to false for forms that strictly require an active internet connection.
  final bool isDraftCapable;

  final String? onlineLabel;
  final String? draftLabel;

  String _getSubmitLabel() {
    return onlineLabel ?? Statics.getLabel('Submit');
  }

  @override
  Widget build(BuildContext context) {
    if (readOnly) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            Statics.getLabel('canNotMakeChanges'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.grey),
          ),
        ),
      );
    }

    if (isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Reactively watch NetworkProvider provided at app root
    final network = context.watch<NetworkProvider>();
    final isBlocked = network.isBlocked;
    final isSlow = network.isSlow;

    final Color buttonColor;
    final String label;
    final IconData icon;
    final String subHint;
    final VoidCallback? activeOnPressed;

    if (isBlocked) {
      if (isDraftCapable) {
        buttonColor = Colors.amber.shade900;
        label = Statics.getLabel("SaveAsDraftLabel");
        icon = Icons.save_as_rounded;
        subHint = 'Saves locally on device';
        activeOnPressed = onPressed;
      } else {
        buttonColor = Colors.grey.shade400;
        label = Statics.getLabel('OfflineLabel');
        icon = Icons.cloud_off_rounded;
        subHint = 'Internet required to submit';
        activeOnPressed = null; // Disabled when offline in non-draft forms
      }
    } else {
      buttonColor = Theme.of(context).primaryColor;
      label = _getSubmitLabel();
      icon = isSlow ? Icons.speed_rounded : Icons.cloud_upload_outlined;
      subHint = isSlow ? 'Slow connection' : '';
      activeOnPressed = onPressed;
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: buttonColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: MaterialButton(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: buttonColor,
              disabledColor: Colors.grey.shade300,
              textColor: Colors.white,
              onPressed: activeOnPressed,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (subHint.trim().isNotEmpty)
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                subHint,
                key: ValueKey(subHint),
                style: TextStyle(
                  fontSize: 11,
                  color: isBlocked && isDraftCapable ? Colors.amber.shade900 : Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
