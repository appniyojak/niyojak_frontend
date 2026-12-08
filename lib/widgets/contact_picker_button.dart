import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';

import '../helpers/static_data.dart' as Statics;

/// Represents a contact selected from the device phonebook with a normalized
/// 10-digit Indian mobile number and trimmed display name.
class PickedContact {
  final String mobile;
  final String name;

  const PickedContact({
    required this.mobile,
    required this.name,
  });
}

/// Strips non-digit characters and returns the trailing 10 digits when longer.
String normalizeIndianMobile(String raw) {
  final digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length > 10) {
    return digits.substring(digits.length - 10);
  }
  return digits;
}

/// Opens the device phonebook, normalizes the selected number to 10 digits,
/// optionally shows a confirmation dialog with customizable [confirmTitle] and
/// [confirmMessage], populates [mobileController] / [nameController] if
/// provided, and returns the selected [PickedContact] (or `null` if cancelled).
Future<PickedContact?> pickFromContacts({
  required BuildContext context,
  TextEditingController? mobileController,
  TextEditingController? nameController,
  bool overwriteName = true,
  bool showConfirmDialog = false,
  String? confirmTitle,
  String? confirmMessage,
  String? confirmProceedText,
  String? chooseDifferentText,
  void Function(PickedContact preview)? onPreviewPicked,
  void Function(PickedContact contact)? onContactPicked,
}) async {
  final contactPicker = FlutterNativeContactPicker();
  try {
    final contact = await contactPicker.selectPhoneNumber();
    if (contact == null || !context.mounted) return null;

    final rawPhone = (contact.selectedPhoneNumber?.trim().isNotEmpty == true)
        ? contact.selectedPhoneNumber!
        : (contact.phoneNumbers?.isNotEmpty == true ? contact.phoneNumbers!.first : '');
    final normalized = normalizeIndianMobile(rawPhone);
    final fullName = (contact.fullName ?? '').trim();

    if (normalized.length != 10) {
      Statics.showToast(Statics.getLabel('noPhoneInContact'));
      return null;
    }

    final result = PickedContact(mobile: normalized, name: fullName);
    onPreviewPicked?.call(result);

    if (showConfirmDialog) {
      final action = await showDialog<String>(
        context: context,
        barrierDismissible: true,
        builder: (confirmCtx) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text(
              confirmTitle ?? Statics.getLabel('confirmSelectedContactTitle'),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (fullName.isNotEmpty) ...[
                  Text(fullName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                ],
                Text(
                  normalized,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.purple),
                ),
                const SizedBox(height: 10),
                Text(
                  confirmMessage ?? Statics.getLabel('confirmSelectedContactMsg'),
                  style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(confirmCtx).pop('re_pick'),
                child: Text(chooseDifferentText ?? Statics.getLabel('chooseDifferent')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8E24AA),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Navigator.of(confirmCtx).pop('proceed'),
                child: Text(confirmProceedText ?? Statics.getLabel('proceedNext')),
              ),
            ],
          );
        },
      );

      if (!context.mounted) return null;
      if (action == 're_pick') {
        return pickFromContacts(
          context: context,
          mobileController: mobileController,
          nameController: nameController,
          overwriteName: overwriteName,
          showConfirmDialog: showConfirmDialog,
          confirmTitle: confirmTitle,
          confirmMessage: confirmMessage,
          confirmProceedText: confirmProceedText,
          chooseDifferentText: chooseDifferentText,
          onPreviewPicked: onPreviewPicked,
          onContactPicked: onContactPicked,
        );
      }
      if (action != 'proceed') {
        return null;
      }
    }

    if (mobileController != null) {
      mobileController.text = normalized;
    }
    if (nameController != null && fullName.isNotEmpty) {
      if (overwriteName || nameController.text.trim().isEmpty) {
        nameController.text = fullName;
      }
    }

    onContactPicked?.call(result);
    return result;
  } catch (e, st) {
    log('Error picking contact: $e', error: e, stackTrace: st);
    Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
    return null;
  }
}

/// Reusable phonebook contact-picker icon button that populates [mobileController]
/// and optionally [nameController], with optional confirmation dialog support.
class ContactPickerButton extends StatelessWidget {
  final TextEditingController? mobileController;
  final TextEditingController? nameController;
  final bool enabled;
  final bool overwriteName;
  final bool showConfirmDialog;
  final String? confirmTitle;
  final String? confirmMessage;
  final String? confirmProceedText;
  final String? chooseDifferentText;
  final String? tooltip;
  final Color backgroundColor;
  final Color iconColor;
  final double iconSize;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final void Function(PickedContact preview)? onPreviewPicked;
  final void Function(PickedContact contact)? onContactPicked;

  const ContactPickerButton({
    super.key,
    this.mobileController,
    this.nameController,
    this.enabled = true,
    this.overwriteName = true,
    this.showConfirmDialog = false,
    this.confirmTitle,
    this.confirmMessage,
    this.confirmProceedText,
    this.chooseDifferentText,
    this.tooltip,
    this.backgroundColor = const Color(0xFF8E24AA),
    this.iconColor = Colors.white,
    this.iconSize = 22,
    this.padding = const EdgeInsets.all(10),
    this.borderRadius = 10,
    this.onPreviewPicked,
    this.onContactPicked,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? Statics.getLabel('pickFromContacts'),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: enabled
            ? () => pickFromContacts(
                  context: context,
                  mobileController: mobileController,
                  nameController: nameController,
                  overwriteName: overwriteName,
                  showConfirmDialog: showConfirmDialog,
                  confirmTitle: confirmTitle,
                  confirmMessage: confirmMessage,
                  confirmProceedText: confirmProceedText,
                  chooseDifferentText: chooseDifferentText,
                  onPreviewPicked: onPreviewPicked,
                  onContactPicked: onContactPicked,
                )
            : null,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: enabled ? backgroundColor : backgroundColor.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(Icons.contact_phone_rounded, color: iconColor, size: iconSize),
        ),
      ),
    );
  }
}
