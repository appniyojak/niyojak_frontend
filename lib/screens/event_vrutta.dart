import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:niyojak_prod/screens/event_attendance_screen.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/file_picker_helper.dart';
import '../helpers/static_data.dart' as Statics;
import '../models/response_model/event_vrutta_list_resp_model.dart';
import '../utils/globals.dart';
import 'shakha_pustika/download_play_cell_widget.dart';

class EventVrutta extends StatefulWidget {
  static const String routeName = '/event-vrutta-screen';

  @override
  _EventVruttaState createState() => _EventVruttaState();
}

class _EventVruttaState extends State<EventVrutta> {
  Statics.ScreenArguments? args;
  var eventID;
  var viewType;

  var _isFirstCall = true;
  bool _isFetchingData = false;
  bool _isSaving = false;
  bool _isDownloadingFile = false;

  EventVruttaNewRespModel? _vruttaData;

  // Editing state for Vruttadetail
  bool _isEditingMahiti = false;
  final TextEditingController _mahitiController = TextEditingController();
  String _initialMahiti = "";
  String _existingFilePath = "";
  AppPickedFile? _newPickedFile;
  bool _isExistingMediaRemoved = false;

  // Visual Theme matching ViewPustikaScreen (_buildResultsBook)
  static const Color _saffron = Color(0xFF8600D4);
  static const Color _saffron2 = Color(0xFFC320F0);
  static const Color _gold = Color(0xFF8620A8);
  static const Color _warmBg = Color(0xFFFCE5FF);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstCall) {
      args = ModalRoute.of(context)!.settings.arguments as Statics.ScreenArguments;
      eventID = args!.itemID;
      viewType = args!.viewType;
      _getVruttaList();
    }
    _isFirstCall = false;
  }

  @override
  void dispose() {
    _mahitiController.dispose();
    super.dispose();
  }

  bool get _canEdit => viewType == "EditVrutta" || viewType == null;

  Future<void> _getVruttaList() async {
    setState(() {
      _isFetchingData = true;
    });

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      if (mounted) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
        setState(() {
          _isFetchingData = false;
        });
      }
      return;
    }

    try {
      final data = await Statics.getEventVruttaList(eventID, null);
      if (!mounted) return;

      setState(() {
        _vruttaData = data;
        _initialMahiti = data?.vruttadetail?.mahiti ?? "";
        _mahitiController.text = _initialMahiti;
        _existingFilePath = data?.vruttadetail?.filepath ?? "";
        _newPickedFile = null;
        _isExistingMediaRemoved = false;
        _isEditingMahiti = false;
        _isFetchingData = false;
      });
    } catch (e, stack) {
      log("Error fetching event vrutta: $e\n$stack");
      if (!mounted) return;
      setState(() {
        _isFetchingData = false;
      });
      Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
    }
  }

  Future<void> _pickMediaFile() async {
    try {
      final picked = await AppFilePicker.pickFile(
        context: context,
        mode: FilePickMode.any,
        maxImageSizeMb: 5.0,
        maxNonImageSizeMb: 10.0,
      );
      if (picked != null) {
        setState(() {
          _newPickedFile = picked;
          _isExistingMediaRemoved = false;
        });
      }
    } catch (e) {
      log("Error picking file: $e");
      Statics.showToast("Could not pick file");
    }
  }

  Future<void> _onSave() async {
    if (_isSaving) return;

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      return;
    }

    setState(() => _isSaving = true);

    try {
      String base64Data = "";
      String filepathToSend = _existingFilePath;

      if (_isExistingMediaRemoved && _newPickedFile == null) {
        // Previously added media removed and no new file selected: send empty/null for both
        filepathToSend = "";
        base64Data = "";
      } else if (_newPickedFile != null) {
        // If file changed, empty filepath and send base64
        filepathToSend = "";
        base64Data = _newPickedFile!.base64DataUrl;
      }

      final body = {
        "EventID": int.parse(eventID.toString()),
        "ModifiedBy": int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0"),
        "mahiti": _mahitiController.text.trim(),
        "base64": base64Data,
        "filepath": filepathToSend,
      };

      final response = await Statics.saveEventVruttaForApp(json.encode(body));

      if (!mounted) return;

      final isSuccess = response.toLowerCase().contains("success") || response == "200" || response.toLowerCase().contains("saved");

      if (isSuccess) {
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
        await _getVruttaList();
      } else {
        Statics.showToast(response.isNotEmpty ? response : Statics.getLabel('unableToCompleteProcess'));
      }
    } catch (e, stack) {
      log("Save error: $e\n$stack");
      if (mounted) {
        Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _resolveFileUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = Statics.baseUrl.endsWith('/') ? Statics.baseUrl : '${Statics.baseUrl}/';
    final rel = path.startsWith('/') ? path.substring(1) : path;
    return '$base$rel';
  }

  bool _isAudio(String path) {
    const audioExt = ['.mp3', '.wav', '.m4a', '.aac', '.ogg'];
    final lower = path.toLowerCase();
    return audioExt.any((ext) => lower.endsWith(ext));
  }

  bool _isImage(String path) {
    const imageExt = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
    final lower = path.toLowerCase();
    return imageExt.any((ext) => lower.endsWith(ext));
  }

  String _getFileTypeDisplayName(String pathOrExt) {
    final lower = pathOrExt.toLowerCase();
    if (_isAudio(lower) || lower == 'mp3' || lower == 'wav' || lower == 'm4a' || lower == 'aac' || lower == 'ogg') {
      return Statics.getLabel('AudioFile', returnKey: true);
    } else if (_isImage(lower) || lower == 'jpg' || lower == 'jpeg' || lower == 'png' || lower == 'webp' || lower == 'gif' || lower == 'bmp') {
      return Statics.getLabel('Image', returnKey: true);
    } else if (lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.avi') || lower.endsWith('.mkv') || lower == 'mp4' || lower == 'mov' || lower == 'avi' || lower == 'mkv') {
      return Statics.getLabel('Video', returnKey: true);
    } else if (lower.endsWith('.pdf') || lower == 'pdf') {
      return "PDF ${Statics.getLabel('Document', returnKey: true)}";
    } else if (lower.endsWith('.doc') || lower.endsWith('.docx') || lower.endsWith('.xls') || lower.endsWith('.xlsx') || lower == 'doc' || lower == 'docx' || lower == 'xls' || lower == 'xlsx') {
      return Statics.getLabel('Document', returnKey: true);
    }
    return Statics.getLabel('File', returnKey: true);
  }

  Future<void> _openAnyaFile(int id, String url, String filenameSave) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) {
      Statics.showToast(Statics.getLabel('ProblemMassage'));
      return;
    }

    final filename = "${filenameSave}_${url.split("/").last}";

    if (_isImage(uri.path)) {
      _showGalleryDialog(url, filename);
      return;
    }

    try {
      await _downloadAndOpenFile(id, url, filename);
    } catch (e) {
      Statics.showToast(Statics.getLabel('ProblemMassage'));
    }
  }

  Future<void> _downloadAndOpenFile(int id, String url, String fileName) async {
    setState(() => _isDownloadingFile = true);

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final Directory dir = await getApplicationDocumentsDirectory();
        final String savePath = "${dir.path}/$fileName";
        final File file = File(savePath);
        await file.writeAsBytes(response.bodyBytes);

        await OpenFilex.open(savePath);
      } else {
        Statics.showToast(Statics.getLabel('DownloadFailed'));
      }
    } catch (e) {
      log("Error downloading file: $e");
      Statics.showToast(Statics.getLabel('DownloadFailed'));
    } finally {
      if (mounted) {
        setState(() => _isDownloadingFile = false);
      }
    }
  }

  void _showGalleryDialog(String baseUrl, String filename) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          color: Colors.transparent,
          padding: const EdgeInsets.all(20),
          child: StatefulBuilder(builder: (context, set) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Statics.getLabel("DoDownload"),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      onPressed: _isDownloadingFile
                          ? null
                          : () async {
                              set(() => _isDownloadingFile = true);
                              await MyAppGlobals.downloadFile(baseUrl, filename);
                              set(() => _isDownloadingFile = false);
                            },
                      icon: _isDownloadingFile
                          ? const SizedBox(
                              width: 17,
                              height: 17,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.download, color: Colors.purple),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: CachedNetworkImage(
                    imageUrl: baseUrl,
                    errorWidget: (_, __, ___) => SizedBox(
                      width: double.infinity,
                      height: 150,
                      child: Center(child: Text(Statics.getLabel("errorOccurred"))),
                    ),
                    progressIndicatorBuilder: (_, __, ___) => const SizedBox(
                      width: double.infinity,
                      height: 150,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  void _showNamesDialog(String title, List<NamesModel>? names) {
    showDialog(
      context: context,
      builder: (ctx) {
        final list = names ?? [];
        final hasAnyReason = list.any((e) => (e.reason ?? '').trim().isNotEmpty);

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          child: _NamesDialogContent(
            title: title,
            list: list,
            hasAnyReason: hasAnyReason,
          ),
        );
      },
    );
  }

  Widget _buildDivider(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: Divider(color: _gold.withOpacity(0.35), thickness: 1)),
          Icon(Icons.circle, size: 4, color: _gold.withOpacity(0.6)),
          Text(
            title,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: _saffron, letterSpacing: 0.2),
          ),
          Icon(Icons.circle, size: 4, color: _gold.withOpacity(0.6)),
          Expanded(child: Divider(color: _gold.withOpacity(0.35), thickness: 1)),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value, {Color? iconColor}) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        spacing: 8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor ?? _saffron),
          Text(
            '${Statics.getLabel(label, returnKey: true)}: ',
            textAlign: TextAlign.start,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF555555)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.start,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Color(0xFF222222)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountRow({
    required String label,
    required int count,
    required Color color,
    required VoidCallback onEyeTap,
  }) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            Statics.getLabel(label, returnKey: true),
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF333333)),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.35), width: 1),
          ),
          child: Text(
            count.toString(),
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: color),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: Icon(Icons.visibility_rounded, size: 18, color: _saffron),
          tooltip: 'View Members',
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          onPressed: onEyeTap,
        ),
      ],
    );
  }

  // 1. Top Part: Event Details
  Widget _buildEventDetailsSection(Eventdetail? details) {
    if (details == null) return const SizedBox.shrink();

    final fromDateStr = details.fromDate ?? '';
    final toDateStr = details.toDate ?? '';
    final fromTime = details.fromTimeStr ?? '';
    final toTime = details.toTimeStr ?? '';

    String dateTimeStr = fromDateStr;
    if (fromTime.isNotEmpty) dateTimeStr += ' $fromTime';
    if (toDateStr.isNotEmpty && toDateStr != fromDateStr) dateTimeStr += ' - $toDateStr';
    if (toTime.isNotEmpty) dateTimeStr += ' ($toTime)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 7),
        _buildInfoRow(Icons.event_rounded, "EventName", details.eventName),
        // _buildInfoRow(Icons.category_rounded, "प्रकार", details.eventType),
        _buildInfoRow(Icons.access_time_rounded, "eventDate", (details.eventdate ?? "")),
        _buildInfoRow(Icons.location_on_rounded, "Venue", details.venue),
        _buildInfoRow(
          Icons.person_outline_rounded,
          "EventOwner",
          details.ownerSwayamsevakName != null ? '${details.ownerSwayamsevakName} (${details.ownerSwayamsevakMobileNumber ?? '-'})' : null,
        ),
        _buildInfoRow(Icons.description_outlined, "Description", details.description),
        _buildInfoRow(Icons.checklist_rounded, "PreparationDetail", details.preparationDetail),
        _buildInfoRow(Icons.account_tree_outlined, "Level", details.trail),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildExpandableAttendanceCard({
    required String title,
    required IconData icon,
    required int totalCount,
    required VoidCallback onViewAll,
    required List<Widget> children,
    bool initiallyExpanded = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _gold.withOpacity(0.25)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          iconColor: _saffron,
          collapsedIconColor: _saffron,
          title: Row(
            children: [
              Icon(icon, size: 18, color: _saffron),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: _warmBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _gold.withOpacity(0.35), width: 1),
                ),
                child: Text(
                  totalCount.toString(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _saffron),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: onViewAll,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Text(
                    Statics.getLabel("seeAll"),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _saffron,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
          children: [
            const Divider(height: 8),
            Column(
              spacing: 6,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ],
        ),
      ),
    );
  }

  // 2. Middle Part: Apekshit & Upasthit Counts
  Widget _buildAttendanceCountsSection(EventVruttaNewRespModel data) {
    final apekshit = data.apekshitcount;
    final upasit = data.upasitcount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        // Apekshit Expandable Card
        _buildExpandableAttendanceCard(
          title: Statics.getLabel("expectedAttendees"),
          icon: Icons.playlist_add_check_circle_outlined,
          totalCount: apekshit?.totalExpected ?? 0,
          initiallyExpanded: false,
          onViewAll: () {
            final all = [
              ...?data.apekshitPresent,
              ...?data.apekshitHalfpresent,
              ...?data.apekshitAbsent,
              ...?data.apekshitNotSure,
              ...?data.apekshitnoResponse,
            ];
            _showNamesDialog("${Statics.getLabel("Apekshit")} - ${Statics.getLabel("allOnly")}", all);
          },
          children: [
            _buildCountRow(
              label: "sadbhavReportTable7",
              count: apekshit?.totalExpected ?? 0,
              color: _gold,
              onEyeTap: () {
                final all = [
                  ...?data.apekshitPresent,
                  ...?data.apekshitHalfpresent,
                  ...?data.apekshitAbsent,
                  ...?data.apekshitNotSure,
                  ...?data.apekshitnoResponse,
                ];
                _showNamesDialog("${Statics.getLabel("Apekshit")} - ${Statics.getLabel("sadbhavReportTable7")}", all);
              },
            ),
            _buildCountRow(
              label: AttendanceStatus.present.label,
              count: apekshit?.totalPresentCnt ?? 0,
              color: Colors.green.shade700,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Apekshit")} - ${AttendanceStatus.present.label}", data.apekshitPresent),
            ),
            _buildCountRow(
              label: AttendanceStatus.half.label,
              count: apekshit?.totalHalfpresentCnt ?? 0,
              color: Colors.orange.shade800,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Apekshit")} - ${AttendanceStatus.half.label}", data.apekshitHalfpresent),
            ),
            _buildCountRow(
              label: "ConfirmationNo",
              count: apekshit?.totalAbsentCnt ?? 0,
              color: Colors.red.shade700,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Apekshit")} - ${AttendanceStatus.absent.label}", data.apekshitAbsent),
            ),
            _buildCountRow(
              label: AttendanceStatus.notSure.label,
              count: apekshit?.totalNotSureCnt ?? data.apekshitNotSure?.length ?? 0,
              color: AttendanceStatus.notSure.fgColor,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Apekshit")} - ${AttendanceStatus.notSure.label}", data.apekshitNotSure),
            ),
            _buildCountRow(
              label: AttendanceStatus.noResponse.label,
              count: apekshit?.noResponseCnt ?? 0,
              color: Colors.grey.shade700,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Apekshit")} - ${AttendanceStatus.noResponse.label}", data.apekshitnoResponse),
            ),
          ],
        ),

        const SizedBox(height: 6),

        // Upasthit Expandable Card
        _buildExpandableAttendanceCard(
          title: Statics.getLabel("liveAttd"),
          icon: Icons.fact_check_outlined,
          totalCount: upasit?.totalExpected ?? 0,
          initiallyExpanded: false,
          onViewAll: () {
            final all = [
              ...?data.upasitPresent,
              ...?data.upasitHalfpresent,
              ...?data.upasitAbsent,
              ...?data.upasitNotSure,
              ...?data.upasitnoResponse,
            ];
            _showNamesDialog("${Statics.getLabel("Present")} - ${Statics.getLabel("allOnly")}", all);
          },
          children: [
            _buildCountRow(
              label: "sadbhavReportTable8",
              count: upasit?.totalExpected ?? 0,
              color: _gold,
              onEyeTap: () {
                final all = [
                  ...?data.upasitPresent,
                  ...?data.upasitHalfpresent,
                  ...?data.upasitAbsent,
                  ...?data.upasitNotSure,
                  ...?data.upasitnoResponse,
                ];
                _showNamesDialog("${Statics.getLabel("Present")} - ${Statics.getLabel("totalanya_upastiti")}", all);
              },
            ),
            _buildCountRow(
              label: AttendanceStatus.present.label,
              count: upasit?.totalPresentCnt ?? 0,
              color: Colors.green.shade700,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Present")} - ${AttendanceStatus.present.label}", data.upasitPresent),
            ),
            _buildCountRow(
              label: AttendanceStatus.half.label,
              count: upasit?.totalHalfpresentCnt ?? 0,
              color: Colors.orange.shade800,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Present")} - ${AttendanceStatus.half.label}", data.upasitHalfpresent),
            ),
            _buildCountRow(
              label: AttendanceStatus.absent.label,
              count: upasit?.totalAbsentCnt ?? 0,
              color: Colors.red.shade700,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Present")} - ${AttendanceStatus.absent.label}", data.upasitAbsent),
            ),
            _buildCountRow(
              label: AttendanceStatus.notSure.label,
              count: upasit?.totalNotSureCnt ?? data.upasitNotSure?.length ?? 0,
              color: AttendanceStatus.notSure.fgColor,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Present")} - ${AttendanceStatus.notSure.label}", data.upasitNotSure),
            ),
            _buildCountRow(
              label: AttendanceStatus.noResponse.label,
              count: upasit?.noResponseCnt ?? 0,
              color: Colors.grey.shade700,
              onEyeTap: () => _showNamesDialog("${Statics.getLabel("Present")} - ${AttendanceStatus.noResponse.label}", data.upasitnoResponse),
            ),
          ],
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  // 3. Bottom Part: Vruttadetail with Mahiti & Media
  Widget _buildVruttaDetailSection(Vruttadetail? vrutta) {
    final hasExistingFile = _existingFilePath.isNotEmpty && !_isExistingMediaRemoved;
    final hasNewFile = _newPickedFile != null;
    final existingUrl = _resolveFileUrl(_existingFilePath);
    final hasAudio = hasExistingFile && _isAudio(_existingFilePath);
    final hasImage = hasExistingFile && _isImage(_existingFilePath);

    final bool isMahitiChanged = _mahitiController.text.trim() != _initialMahiti.trim();
    final bool isMediaRemoved = _isExistingMediaRemoved && _existingFilePath.isNotEmpty;
    final bool canSave = _canEdit && (isMahitiChanged || hasNewFile || isMediaRemoved || _isEditingMahiti);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),

        // Mahiti Block
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.35),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _gold.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.notes_rounded, size: 18, color: _saffron),
                      const SizedBox(width: 6),
                      Text(
                        Statics.getLabel("eventDetail"),
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                      ),
                    ],
                  ),
                  if (!_isEditingMahiti)
                    Row(
                      children: [
                        if (_mahitiController.text.trim().isNotEmpty)
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              await Clipboard.setData(ClipboardData(text: _mahitiController.text.trim()));
                              if (context.mounted) {
                                Statics.showToast('Text copied to clipboard');
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.copy_rounded, size: 13, color: Colors.grey.shade700),
                                  const SizedBox(width: 3),
                                  Text(
                                    Statics.getLabel('copy', returnKey: true),
                                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (_canEdit) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () {
                              setState(() {
                                _isEditingMahiti = true;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.edit_rounded, size: 13, color: _saffron),
                                  const SizedBox(width: 3),
                                  Text(
                                    Statics.getLabel("Edit"),
                                    style: const TextStyle(fontSize: 12.5, color: _saffron, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    )
                  else
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        setState(() {
                          _isEditingMahiti = false;
                          _mahitiController.text = _initialMahiti;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Text(
                          Statics.getLabel('Cancel', returnKey: true),
                          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 12),
              if (_isEditingMahiti)
                TextFormField(
                  controller: _mahitiController,
                  maxLines: 6,
                  minLines: 3,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    hintText: "${Statics.getLabel("VruttaDetailsValidationMessage")}...",
                    fillColor: Colors.white,
                    filled: true,
                    isDense: true,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    _mahitiController.text.trim().isEmpty ? Statics.getLabel("NoDataFound") : _mahitiController.text,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: _mahitiController.text.trim().isEmpty ? Colors.grey.shade600 : Colors.black87,
                      fontStyle: _mahitiController.text.trim().isEmpty ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Media Block
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.35),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _gold.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.attachment_rounded, size: 18, color: _saffron),
                      const SizedBox(width: 6),
                      Text(
                        Statics.getLabel("eventMedia"),
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                      ),
                    ],
                  ),
                  if (_canEdit)
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: _pickMediaFile,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(hasNewFile || hasExistingFile ? Icons.edit_rounded : Icons.add_circle, size: 13, color: _saffron),
                            const SizedBox(width: 3),
                            Text(
                              Statics.getLabel(hasNewFile || hasExistingFile ? "change" : "AddButton", returnKey: true),
                              style: const TextStyle(fontSize: 12.5, color: _saffron, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 12),

              // Newly selected file
              if (hasNewFile)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade400),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.upload_file_rounded, color: Colors.green.shade700, size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getFileTypeDisplayName(_newPickedFile!.extension),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "${(_newPickedFile!.sizeInBytes / 1024).toStringAsFixed(1)} KB${_newPickedFile!.wasCompressed ? ' (Compressed)' : ' (New file chosen)'}",
                              style: TextStyle(fontSize: 11.5, color: Colors.green.shade800),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red, size: 18),
                        onPressed: () => setState(() => _newPickedFile = null),
                        tooltip: "Remove",
                      ),
                    ],
                  ),
                )
              // Existing Audio
              else if (hasAudio)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: DownloadPlayCell(
                          pkid: int.tryParse(eventID.toString()) ?? 0,
                          tablename: 'eventvrutta',
                          remoteRelativePath: _existingFilePath,
                          resolvedUrlForDiskCheck: existingUrl,
                          title: _vruttaData?.eventdetail?.eventName ?? 'Event Vrutta Audio',
                          showDeleteIcon: true,
                          hasDatabaseTable: false,
                        ),
                      ),
                      if (_canEdit)
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red, size: 18),
                          onPressed: () => setState(() => _isExistingMediaRemoved = true),
                          tooltip: "Remove",
                        ),
                    ],
                  ),
                )
              // Existing Image
              else if (hasImage)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _showGalleryDialog(existingUrl, _existingFilePath.split('/').last),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: CachedNetworkImage(
                                  imageUrl: existingUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => const Icon(Icons.image, size: 36, color: Colors.grey),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getFileTypeDisplayName(_existingFilePath),
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _saffron, decoration: TextDecoration.underline),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(Statics.getLabel("tapToViewImage"), style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.open_in_new, size: 16, color: _saffron),
                            ],
                          ),
                        ),
                      ),
                      if (_canEdit)
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red, size: 18),
                          onPressed: () => setState(() => _isExistingMediaRemoved = true),
                          tooltip: "Remove",
                        ),
                    ],
                  ),
                )
              // Existing File (PDF, docx, mp4, etc.)
              else if (hasExistingFile)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _openAnyaFile(int.tryParse(eventID.toString()) ?? 0, existingUrl, "EventVrutta_${eventID}"),
                          child: Row(
                            children: [
                              Icon(
                                _existingFilePath.toLowerCase().endsWith('.mp4') || _existingFilePath.toLowerCase().endsWith('.mov')
                                    ? Icons.videocam_rounded
                                    : (_existingFilePath.toLowerCase().endsWith('.pdf') ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_rounded),
                                size: 22,
                                color: _saffron,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _getFileTypeDisplayName(_existingFilePath),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: _saffron,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              const Icon(Icons.open_in_new, size: 16, color: _saffron),
                            ],
                          ),
                        ),
                      ),
                      if (_canEdit)
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red, size: 18),
                          onPressed: () => setState(() => _isExistingMediaRemoved = true),
                          tooltip: "Remove",
                        ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    Statics.getLabel("NoMediaAttached"),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Save Button (enabled when modified)
        if (canSave)
          SizedBox(
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canSave ? _saffron : Colors.grey.shade400,
                foregroundColor: Colors.white,
                elevation: canSave ? 3 : 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              ),
              onPressed: canSave && !_isSaving ? _onSave : null,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.save_rounded, size: 18, color: Colors.white),
                        const SizedBox(width: 8),
                        Text(
                          Statics.getLabel('Submit', returnKey: true),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
          ),
      ],
    );
  }

  // Entire book style view inspired by ViewPustikaScreen
  Widget _buildResultsBook() {
    if (_vruttaData == null) {
      return Container(
        alignment: Alignment.center,
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Text(Statics.getLabel('NoInfoText')),
      );
    }

    final eventDetail = _vruttaData!.eventdetail;

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 3, offset: const Offset(0, 1)),
          BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Header with Gradient
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_saffron, _saffron2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.event_available_rounded, color: Colors.white, size: 19),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          eventDetail?.eventName ?? Statics.getLabel('EventVrutta'),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if ((eventDetail?.eventType ?? '').isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      eventDetail!.eventType!,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),

          // Main Card Content
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Top Part: Event details
                _buildEventDetailsSection(eventDetail),

                _buildDivider(Statics.getLabel("AttendanceCounts")), // (Attendance Counts)

                // 2. Middle Part: Apekshit & Upasthit Counts
                _buildAttendanceCountsSection(_vruttaData!),

                _buildDivider(Statics.getLabel("eventDetail")), // (Vrutta Details & Media)

                // 3. Bottom Section: Vruttadetail (mahiti & media)
                _buildVruttaDetailSection(_vruttaData!.vruttadetail),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          Statics.getLabel('Vrutta'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: _getVruttaList,
          ),
        ],
      ),
      body: _isFetchingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: _buildResultsBook(),
            ),
    );
  }
}

class _NamesDialogContent extends StatefulWidget {
  final String title;
  final List<NamesModel> list;
  final bool hasAnyReason;

  const _NamesDialogContent({
    Key? key,
    required this.title,
    required this.list,
    required this.hasAnyReason,
  }) : super(key: key);

  @override
  State<_NamesDialogContent> createState() => _NamesDialogContentState();
}

class _NamesDialogContentState extends State<_NamesDialogContent> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  static const Color _saffron = Color(0xFF8600D4);
  static const Color _gold = Color(0xFF8620A8);
  static const Color _warmBg = Color(0xFFFCE5FF);

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double colIndex = 36.0;
    const double colName = 145.0;
    const double colDaayitva = 120.0;
    const double colMobile = 115.0;
    const double colReason = 130.0;
    const double gap = 8.0;

    final double totalWidth = 20.0 + colIndex + gap + colName + gap + colDaayitva + gap + colMobile + (widget.hasAnyReason ? (gap + colReason) : 0.0);

    return Container(
      padding: const EdgeInsets.all(16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        maxWidth: MediaQuery.sizeOf(context).width * 0.95,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Bar
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: _saffron),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: _warmBg, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  '${widget.list.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _saffron),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(Icons.close),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 16),
          if (widget.list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36),
              child: Center(
                child: Text(
                  Statics.getLabel('noDataFoundTryAnotherSearch', returnKey: true),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                ),
              ),
            )
          else ...[
            // Table with STATIC Header and Scrolling Body
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _gold.withOpacity(0.25), width: 1),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Scrollbar(
                    controller: _horizontalController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _horizontalController,
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: totalWidth,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. STATIC HEADER (remains locked at the top when scrolling body vertically)
                            Container(
                              width: totalWidth,
                              decoration: BoxDecoration(
                                color: _warmBg,
                                border: Border(
                                  bottom: BorderSide(color: _gold.withOpacity(0.35), width: 1.5),
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: colIndex,
                                    child: Text(
                                      '#',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _saffron),
                                    ),
                                  ),
                                  const SizedBox(width: gap),
                                  SizedBox(
                                    width: colName,
                                    child: Text(
                                      Statics.getLabel('Name', returnKey: true),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _saffron),
                                    ),
                                  ),
                                  const SizedBox(width: gap),
                                  SizedBox(
                                    width: colDaayitva,
                                    child: Text(
                                      Statics.getLabel('Daayitva', returnKey: true),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _saffron),
                                    ),
                                  ),
                                  const SizedBox(width: gap),
                                  SizedBox(
                                    width: colMobile,
                                    child: Text(
                                      Statics.getLabel('mobileNumberLabel', returnKey: true),
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _saffron),
                                    ),
                                  ),
                                  if (widget.hasAnyReason) ...[
                                    const SizedBox(width: gap),
                                    SizedBox(
                                      width: colReason,
                                      child: Text(
                                        Statics.getLabel('ReasonLabel', returnKey: true),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _saffron),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // 2. SCROLLABLE BODY ROWS
                            Flexible(
                              child: Scrollbar(
                                controller: _verticalController,
                                thumbVisibility: true,
                                child: SingleChildScrollView(
                                  controller: _verticalController,
                                  scrollDirection: Axis.vertical,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      for (int i = 0; i < widget.list.length; i++)
                                        Container(
                                          width: totalWidth,
                                          decoration: BoxDecoration(
                                            color: i.isEven ? Colors.white : _warmBg.withOpacity(0.2),
                                            border: Border(
                                              bottom: BorderSide(color: Colors.grey.shade200, width: 0.8),
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: colIndex,
                                                child: Text(
                                                  '${i + 1}',
                                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                                                ),
                                              ),
                                              const SizedBox(width: gap),
                                              SizedBox(
                                                width: colName,
                                                child: Text(
                                                  widget.list[i].fullName ?? '-',
                                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                                                ),
                                              ),
                                              const SizedBox(width: gap),
                                              SizedBox(
                                                width: colDaayitva,
                                                child: Text(
                                                  widget.list[i].dname ?? '-',
                                                  style: const TextStyle(fontSize: 12, color: Color(0xFF444444)),
                                                ),
                                              ),
                                              const SizedBox(width: gap),
                                              SizedBox(
                                                width: colMobile,
                                                child: (widget.list[i].mobileNumber ?? '').trim().isNotEmpty
                                                    ? InkWell(
                                                        onTap: () => launchUrl(
                                                          Uri.parse('tel:${widget.list[i].mobileNumber!.trim()}'),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize: MainAxisSize.min,
                                                          children: [
                                                            const Icon(Icons.phone, size: 12.5, color: Colors.blue),
                                                            const SizedBox(width: 3),
                                                            Flexible(
                                                              child: Text(
                                                                widget.list[i].mobileNumber!,
                                                                style: const TextStyle(
                                                                  color: Colors.blue,
                                                                  decoration: TextDecoration.underline,
                                                                  fontSize: 12,
                                                                ),
                                                                overflow: TextOverflow.ellipsis,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                    : const Text('-', style: TextStyle(fontSize: 12)),
                                              ),
                                              if (widget.hasAnyReason) ...[
                                                const SizedBox(width: gap),
                                                SizedBox(
                                                  width: colReason,
                                                  child: Text(
                                                    widget.list[i].reason ?? '-',
                                                    style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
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
        ],
      ),
    );
  }
}
