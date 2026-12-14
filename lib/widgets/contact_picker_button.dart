import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_native_contact_picker/flutter_native_contact_picker.dart';

import '../helpers/static_data.dart' as Statics;

/// Represents a contact selected from the device phonebook with a normalized
/// 10-digit Indian mobile number and trimmed display name.
class PickedContact {
  final String mobile;
  final String name;
  final String? selectedOption;

  const PickedContact({
    required this.mobile,
    required this.name,
    this.selectedOption,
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

/// Prompts the user to pick [fullName] only, [mobile] only, or (when
/// [allowBoth] is true) both, or re-pick another contact.
/// Returns `'name'`, `'mobile'`, `'both'`, `'re_pick'`, or `null`.
Future<String?> showContactFieldChoiceDialog({
  required BuildContext context,
  required String fullName,
  required String mobile,
  bool allowBoth = false,
  String? title,
  String? message,
  String? chooseDifferentText,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) {
      Widget optionCard({
        required IconData icon,
        required String label,
        required String value,
        required String choiceKey,
      }) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(dialogCtx).pop(choiceKey),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200),
              color: Colors.purple.shade50.withValues(alpha: 0.35),
            ),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFF8E24AA), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF8E24AA)),
              ],
            ),
          ),
        );
      }

      final showBothOption = allowBoth && fullName.isNotEmpty && mobile.isNotEmpty;
      final defaultMessage = showBothOption
          ? Statics.getLabel('selectContactFieldBothMsg')
          : Statics.getLabel('selectContactFieldMsg');

      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          title ?? Statics.getLabel('selectContactFieldTitle'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message ?? defaultMessage,
              style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            if (fullName.isNotEmpty) ...[
              optionCard(
                icon: Icons.person_outline,
                label: Statics.getLabel('Name'),
                value: fullName,
                choiceKey: 'name',
              ),
              const SizedBox(height: 10),
            ],
            if (mobile.isNotEmpty)
              optionCard(
                icon: Icons.phone_android,
                label: Statics.getLabel('mobileNumberLabel'),
                value: mobile,
                choiceKey: 'mobile',
              ),
            if (showBothOption) ...[
              const SizedBox(height: 10),
              optionCard(
                icon: Icons.people_outline,
                label: Statics.getLabel('bothNameAndNumber'),
                value: '$fullName • $mobile',
                choiceKey: 'both',
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop('re_pick'),
            child: Text(chooseDifferentText ?? Statics.getLabel('chooseDifferent')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(null),
            child: Text(
              Statics.getLabel('Cancel'),
              style: TextStyle(color: Colors.grey.shade700),
            ),
          ),
        ],
      );
    },
  );
}

/// Applies the user's [choice] (`'name'`, `'mobile'`, or `'both'`) to the
/// provided controllers without overwriting unselected fields.
void applyContactFieldChoice({
  required String choice,
  required PickedContact contact,
  TextEditingController? singleFieldController,
  TextEditingController? mobileController,
  TextEditingController? nameController,
  bool overwriteName = true,
}) {
  void setControllerText(TextEditingController ctrl, String text) {
    ctrl.text = text;
    ctrl.selection = TextSelection.collapsed(offset: text.length);
  }

  switch (choice) {
    case 'name':
      final target = nameController ?? singleFieldController;
      if (target != null && contact.name.isNotEmpty) {
        setControllerText(target, contact.name);
      }
      break;
    case 'mobile':
      final target = mobileController ?? singleFieldController;
      if (target != null && contact.mobile.isNotEmpty) {
        setControllerText(target, contact.mobile);
      }
      break;
    case 'both':
      if (mobileController != null || nameController != null) {
        if (mobileController != null && contact.mobile.isNotEmpty) {
          setControllerText(mobileController, contact.mobile);
        }
        if (nameController != null && contact.name.isNotEmpty) {
          if (overwriteName || nameController.text.trim().isEmpty) {
            setControllerText(nameController, contact.name);
          }
        }
      } else if (singleFieldController != null) {
        final combined = [
          if (contact.name.isNotEmpty) contact.name,
          if (contact.mobile.isNotEmpty) contact.mobile,
        ].join(' - ');
        if (combined.isNotEmpty) {
          setControllerText(singleFieldController, combined);
        }
      }
      break;
  }
}

/// Opens the device phonebook, normalizes the selected number to 10 digits,
/// optionally shows a confirmation dialog with customizable [confirmTitle] and
/// [confirmMessage], populates [mobileController] / [nameController] (or
/// [singleFieldController] when [selectNameOrNumber] is true), and returns the
/// selected [PickedContact] (or `null` if cancelled).
Future<PickedContact?> pickFromContacts({
  required BuildContext context,
  TextEditingController? mobileController,
  TextEditingController? nameController,
  TextEditingController? singleFieldController,
  bool selectNameOrNumber = false,
  bool allowBoth = false,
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

    final rawPhone = (contact.selectedPhoneNumber?.trim().isNotEmpty == true) ? contact.selectedPhoneNumber! : (contact.phoneNumbers?.isNotEmpty == true ? contact.phoneNumbers!.first : '');
    final normalized = normalizeIndianMobile(rawPhone);
    final fullName = (contact.fullName ?? '').trim();

    if (selectNameOrNumber) {
      if (normalized.isEmpty && fullName.isEmpty) {
        Statics.showToast(Statics.getLabel('noPhoneInContact'));
        return null;
      }

      final preview = PickedContact(mobile: normalized, name: fullName);
      onPreviewPicked?.call(preview);

      final choice = await showContactFieldChoiceDialog(
        context: context,
        fullName: fullName,
        mobile: normalized,
        allowBoth: allowBoth,
        title: confirmTitle,
        message: confirmMessage,
        chooseDifferentText: chooseDifferentText,
      );

      if (!context.mounted) return null;
      if (choice == 're_pick') {
        return pickFromContacts(
          context: context,
          mobileController: mobileController,
          nameController: nameController,
          singleFieldController: singleFieldController,
          selectNameOrNumber: selectNameOrNumber,
          allowBoth: allowBoth,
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

      if (choice != 'name' && choice != 'mobile' && choice != 'both') {
        return null;
      }

      final result = PickedContact(
        mobile: normalized,
        name: fullName,
        selectedOption: choice,
      );

      applyContactFieldChoice(
        choice: choice!,
        contact: result,
        singleFieldController: singleFieldController,
        mobileController: mobileController,
        nameController: nameController,
        overwriteName: overwriteName,
      );

      onContactPicked?.call(result);
      return result;
    }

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
/// and optionally [nameController], or [singleFieldController] when
/// [selectNameOrNumber] is true, with optional confirmation dialog support.
class ContactPickerButton extends StatelessWidget {
  final TextEditingController? mobileController;
  final TextEditingController? nameController;
  final TextEditingController? singleFieldController;
  final bool selectNameOrNumber;
  final bool allowBoth;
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
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final void Function(PickedContact preview)? onPreviewPicked;
  final void Function(PickedContact contact)? onContactPicked;

  const ContactPickerButton({
    super.key,
    this.mobileController,
    this.nameController,
    this.singleFieldController,
    this.selectNameOrNumber = false,
    this.allowBoth = false,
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
    this.margin,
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
                  singleFieldController: singleFieldController,
                  selectNameOrNumber: selectNameOrNumber,
                  allowBoth: allowBoth,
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
          margin: margin,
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
