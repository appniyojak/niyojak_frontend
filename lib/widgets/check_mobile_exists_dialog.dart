import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../helpers/static_data.dart' as Statics;
import '../models/response_model/check_mobile_exists_resp_model.dart';
import '../screens/search_sajjan_and_anya_module/edit_sajjan_anya_screen.dart';
import '../screens/swayamsevak_module/edit_module/edit_swayamsevak_screen.dart';
import 'contact_picker_button.dart';

export 'contact_picker_button.dart';

/// Shows the check-registration dialog (`checkmobilenoexits`), supports picking
/// a phonebook contact with confirmation, displays existing record details
/// with Edit redirections if found, or invokes [onNotFound] when absent.
Future<void> showCheckMobileNoExistsDialog({
  required BuildContext context,
  required void Function(String mobile, String? name) onNotFound,
  VoidCallback? onAfterEditSajjanAnya,
  String? title,
  String? message,
  String? confirmTitle,
  String? confirmMessage,
  String? proceedButtonText,
  IconData headerIcon = Icons.how_to_reg_rounded,
  Color? bgColor,
  bool showAddOtherButton = true,
  bool showEditButton = true,
  String? addOtherButtonText,
  String? closeButtonText,
}) async {
  final TextEditingController mobileCtrl = TextEditingController();
  String? pickedContactName;
  String? pickedContactMobile;
  bool isChecking = false;

  await showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: bgColor,
    builder: (dialogCtx) {
      return StatefulBuilder(
        builder: (ctx, setDialogState) {
          Future<void> runMobileCheck(String number, {String? carryName}) async {
            final normalized = number.trim();
            if (normalized.length != 10) {
              Statics.showToast(Statics.getLabel('mobileValidation'));
              return;
            }
            setDialogState(() => isChecking = true);
            final resp = await Statics.checkMobileNoExists(mobileNo: normalized);
            if (!ctx.mounted) return;
            setDialogState(() => isChecking = false);

            if (resp == null) return;

            if (dialogCtx.mounted) {
              Navigator.of(dialogCtx).pop();
            }
            if (!context.mounted) return;

            if (!resp.hasAnyMatch) {
              onNotFound(normalized, carryName);
            } else {
              _showExistingMobileDetailsDialog(
                context: context,
                resp: resp,
                searchedMobile: normalized,
                onAfterEditSajjanAnya: onAfterEditSajjanAnya,
                closeButtonText: closeButtonText,
                addOtherButtonText: addOtherButtonText,
                showEditButton: showEditButton,
                onAddOther: showAddOtherButton
                    ? () {
                        showCheckMobileNoExistsDialog(
                          context: context,
                          onNotFound: onNotFound,
                          onAfterEditSajjanAnya: onAfterEditSajjanAnya,
                          title: title,
                          message: message,
                          confirmTitle: confirmTitle,
                          confirmMessage: confirmMessage,
                          proceedButtonText: proceedButtonText,
                          headerIcon: headerIcon,
                          bgColor: bgColor,
                          showAddOtherButton: showAddOtherButton,
                          addOtherButtonText: addOtherButtonText,
                          closeButtonText: closeButtonText,
                        );
                      }
                    : null,
              );
            }
          }

          return PopScope(
            canPop: !isChecking,
            child: Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 22),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.purple.shade700,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          foregroundColor: Colors.grey.shade700,
                        ),
                        icon: Icon(Icons.arrow_back, color: Colors.white, size: 18),
                        label: Text(
                          Statics.getLabel('getBack'),
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        onPressed: isChecking ? null : () => Navigator.of(dialogCtx).pop(),
                      ),
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3E5F5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(headerIcon, color: const Color(0xFF7B1FA2), size: 32),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title ?? Statics.getLabel('checkRegistrationTitle'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message ?? Statics.getLabel('checkRegistrationSubtitle'),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600, height: 1.4),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: mobileCtrl,
                            enabled: !isChecking,
                            keyboardType: TextInputType.number,
                            maxLength: 10,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (val) {
                              if (pickedContactMobile != null && val.trim() != pickedContactMobile) {
                                pickedContactName = null;
                                pickedContactMobile = null;
                              }
                              setDialogState(() {});
                            },
                            decoration: InputDecoration(
                              labelText: Statics.getLabel('mobileNumberLabel'),
                              labelStyle: const TextStyle(color: Color(0xFF7B1FA2), fontSize: 14),
                              focusedBorder: const UnderlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF7B1FA2), width: 1.5),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ContactPickerButton(
                          mobileController: mobileCtrl,
                          enabled: !isChecking,
                          showConfirmDialog: true,
                          confirmTitle: confirmTitle,
                          confirmMessage: confirmMessage,
                          confirmProceedText: proceedButtonText,
                          onPreviewPicked: (picked) {
                            setDialogState(() {
                              mobileCtrl.text = picked.mobile;
                              pickedContactName = picked.name;
                              pickedContactMobile = picked.mobile;
                            });
                          },
                          onContactPicked: (picked) {
                            pickedContactName = picked.name;
                            pickedContactMobile = picked.mobile;
                            runMobileCheck(picked.mobile, carryName: picked.name);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8E24AA),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                        onPressed: mobileCtrl.text.trim().isEmpty
                            ? null
                            : isChecking
                                ? null
                                : () {
                                    final typed = mobileCtrl.text.trim();
                                    final carryName = (pickedContactMobile == typed) ? pickedContactName : null;
                                    runMobileCheck(typed, carryName: carryName);
                                  },
                        child: isChecking
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    proceedButtonText ?? Statics.getLabel('proceedNext'),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded, size: 20),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
  // mobileCtrl.dispose();
}

void _showExistingMobileDetailsDialog({
  required BuildContext context,
  required CheckMobileNoExistsRespModel resp,
  required String searchedMobile,
  VoidCallback? onAfterEditSajjanAnya,
  VoidCallback? onAddOther,
  String? addOtherButtonText,
  String? closeButtonText,
  bool showEditButton = true,
}) {
  final sw = resp.swayamsevakBasicInfo;
  final sajjan = resp.sajjan;
  final anya = resp.annya;

  String buildTrail(List<String?> parts) {
    return parts.where((v) => v != null && v.trim().isNotEmpty).map((v) => v!.trim()).join(' -> ');
  }

  Widget detailLine(String label, String? val) {
    final clean = (val ?? '').trim();
    if (clean.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
            ),
          ),
          const Text(': ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          Expanded(
            child: Text(clean, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF1F2937))),
          ),
        ],
      ),
    );
  }

  Widget matchSectionCard({
    required String badgeTitle,
    required Color accentColor,
    required List<Widget> rows,
    VoidCallback? onEdit,
  }) {
    showEditButton = resp.isoutside == 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeTitle,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accentColor),
                ),
              ),
              const Spacer(),
              if (showEditButton && onEdit != null)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 15),
                  label: Text(
                    Statics.getLabel('Edit'),
                    style: const TextStyle(fontSize: 12.5, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ...rows,
        ],
      ),
    );
  }

  showDialog(
    context: context,
    builder: (dialogCtx) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.info_outline_rounded, color: Colors.orange.shade700, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Statics.getLabel('recordAlreadyExists'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
                        ),
                        Text(
                          searchedMobile,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.purple.shade700),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                  ),
                ],
              ),
              const Divider(height: 18),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (resp.hasSwayamsevak)
                        matchSectionCard(
                          badgeTitle: '${Statics.getLabel('existsInSection')}: ${Statics.getLabel('swayamsevakTypeLabel')}',
                          accentColor: Colors.deepPurple,
                          onEdit: (sw?.swayamsevakID != null && sw!.swayamsevakID! > 0)
                              ? () {
                                  Navigator.of(dialogCtx).pop();
                                  Navigator.of(context).pushNamed(
                                    EditSwayamsevakScreen.routeName,
                                    arguments: Statics.ScreenArgumentsNew(sw.swayamsevakID!, 'EditMenu'),
                                  );
                                }
                              : null,
                          rows: [
                            detailLine(Statics.getLabel('FullName'), sw?.fullName),
                            detailLine(Statics.getLabel('mobileNumberLabel'), sw?.mobileNumber),
                            detailLine(Statics.getLabel('Email'), sw?.email),
                            detailLine(Statics.getLabel('Level'), sw?.linkedGeoUnitName),
                            detailLine(Statics.getLabel('LinkedShaakhaa'), sw?.linkedShaakhaaName),
                          ],
                        ),
                      if (resp.hasSajjan)
                        matchSectionCard(
                          badgeTitle: '${Statics.getLabel('existsInSection')}: ${Statics.getLabel('SajjanShakti')}',
                          accentColor: Colors.purple,
                          onEdit: sajjan != null
                              ? () {
                                  Navigator.of(dialogCtx).pop();
                                  Navigator.of(context).pushNamed(
                                    EditSajjanAnyaScreen.routeName,
                                    arguments: {'sajjanAnyaType': 1, 'sajjanAnyaModel': sajjan.toJson()},
                                  ).then((value) => value == true ? onAfterEditSajjanAnya?.call() : null);
                                }
                              : null,
                          rows: [
                            detailLine(Statics.getLabel('name'), sajjan?.name),
                            detailLine(Statics.getLabel('doorabhaash'), sajjan?.doorabhaash),
                            detailLine(
                              Statics.getLabel('GeoUnit'),
                              buildTrail([
                                sajjan?.mahanagar,
                                sajjan?.vibhag,
                                sajjan?.bhaag,
                                sajjan?.nagar,
                                sajjan?.upnagar,
                                sajjan?.mandal,
                                sajjan?.vastigram,
                              ]),
                            ),
                            detailLine(Statics.getLabel('address'), sajjan?.address),
                            detailLine(Statics.getLabel('OrganizationName'), sajjan?.sanstheCheNaav),
                            detailLine(Statics.getLabel('kontyaPadavar'), sajjan?.sansthechaKuthalaPadavar),
                            detailLine(Statics.getLabel('shreni'), sajjan?.selectedDropdownValueName),
                            detailLine(Statics.getLabel('samparkSthiti'), sajjan?.selectedDropdownValueName1),
                          ],
                        ),
                      if (resp.hasAnya)
                        matchSectionCard(
                          badgeTitle: '${Statics.getLabel('existsInSection')}: ${Statics.getLabel('anyaPrabhaviLok')}',
                          accentColor: Colors.teal.shade700,
                          onEdit: anya != null
                              ? () {
                                  Navigator.of(dialogCtx).pop();
                                  Navigator.of(context).pushNamed(
                                    EditSajjanAnyaScreen.routeName,
                                    arguments: {'sajjanAnyaType': 0, 'sajjanAnyaModel': anya.toJson()},
                                  ).then((value) => value == true ? onAfterEditSajjanAnya?.call() : null);
                                }
                              : null,
                          rows: [
                            detailLine(Statics.getLabel('name'), anya?.name),
                            detailLine(Statics.getLabel('doorabhaash'), anya?.doorabhaash),
                            detailLine(
                              Statics.getLabel('GeoUnit'),
                              buildTrail([
                                anya?.mahanagar,
                                anya?.vibhag,
                                anya?.bhaag,
                                anya?.nagar,
                                anya?.upnagar,
                                anya?.mandal,
                                anya?.vastigram,
                              ]),
                            ),
                            detailLine(Statics.getLabel('address'), anya?.address),
                            detailLine(Statics.getLabel('shreni'), anya?.selectedDropdownValueName),
                            detailLine(Statics.getLabel('upshreni'), anya?.selectedDropdownValueName1),
                            detailLine(Statics.getLabel('samparkSthiti'), anya?.selectedDropdownValueName5),
                            detailLine(Statics.getLabel('anyavisesamahiti'), anya?.anyavisesamahiti),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => Navigator.of(dialogCtx).pop(),
                      child: Text(closeButtonText ?? Statics.getLabel('bandKara')),
                    ),
                  ),
                  if (onAddOther != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade700,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          Navigator.of(dialogCtx).pop();
                          if (context.mounted) {
                            onAddOther();
                          }
                        },
                        child: Text(addOtherButtonText ?? Statics.getLabel('AddOther')),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
