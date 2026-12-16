import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart' as flutter_html;
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:flutter_quill_delta_from_html/parser/html_to_delta.dart';
import 'package:http/http.dart' as http;
import 'package:niyojak_prod/screens/event_attendance_screen.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart' as delta_html;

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
  var eventID;
  var viewType;
  String? _fallbackLat;
  String? _fallbackLng;

  var _isFirstCall = true;
  bool _isFetchingData = false;
  bool _isSaving = false;
  bool _isDownloadingFile = false;

  EventVruttaNewRespModel? _vruttaData;

  // Editing state for Vruttadetail (Quill Rich Text Editor)
  bool _isEditingMahiti = false;
  final quill.QuillController _mahitiQuillController = quill.QuillController.basic();
  final ScrollController _quillScrollController = ScrollController();
  late FocusNode _quillFocusNode;
  String _initialMahiti = "";
  List<MediaFiles> _mediaFiles = [];

  // Visual Theme matching ViewPustikaScreen (_buildResultsBook)
  static const Color _saffron = Color(0xFF8600D4);
  static const Color _saffron2 = Color(0xFFC320F0);
  static const Color _gold = Color(0xFF8620A8);
  static const Color _warmBg = Color(0xFFFCE5FF);

  @override
  void initState() {
    super.initState();
    _quillFocusNode = FocusNode();
    _mahitiQuillController.addListener(_onQuillChanged);
  }

  void _onQuillChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isFirstCall) {
      final rawArgs = ModalRoute.of(context)!.settings.arguments;
      if (rawArgs is Statics.ScreenArgumentsNew) {
        eventID = rawArgs.itemID;
        viewType = rawArgs.viewType;
        if (rawArgs.val is Map) {
          final map = rawArgs.val as Map;
          _fallbackLat = map['lat']?.toString();
          _fallbackLng = map['lng']?.toString();
        }
      } else if (rawArgs is Statics.ScreenArguments) {
        eventID = rawArgs.itemID;
        viewType = rawArgs.viewType;
      }
      _getVruttaList();
    }
    _isFirstCall = false;
  }

  @override
  void dispose() {
    _mahitiQuillController.removeListener(_onQuillChanged);
    _mahitiQuillController.dispose();
    _quillFocusNode.dispose();
    _quillScrollController.dispose();
    super.dispose();
  }

  void _setQuillContentFromStoredValue(String? stored) {
    if (stored == null || stored.trim().isEmpty) {
      _mahitiQuillController.document = quill.Document();
      return;
    }
    try {
      final bodyOnly = _extractBodyContent(stored);
      final delta = HtmlToDelta().convert(bodyOnly);
      _mahitiQuillController.document = quill.Document.fromDelta(delta);
    } catch (e) {
      _mahitiQuillController.document = quill.Document()..insert(0, stored);
    }
    _mahitiQuillController.moveCursorToEnd();
  }

  String _extractBodyContent(String html) {
    final match = RegExp(r'<body[^>]*>([\s\S]*)<\/body>', caseSensitive: false).firstMatch(html);
    return match != null ? match.group(1)!.trim() : html;
  }

  String _htmlToPlainText(String? html) {
    if (html == null || html.trim().isEmpty) return '';
    try {
      final bodyOnly = _extractBodyContent(html);
      final delta = HtmlToDelta().convert(bodyOnly);
      final doc = quill.Document.fromDelta(delta);
      return doc.toPlainText().trim();
    } catch (e) {
      final bodyOnly = _extractBodyContent(html);
      final stripped = bodyOnly
          .replaceAll(RegExp(r'<[^>]*>'), ' ')
          .replaceAll('&nbsp;', ' ')
          .replaceAll('\u000a', ' ')
          .replaceAll('&amp;', '&')
          .replaceAll('&lt;', '<')
          .replaceAll('&gt;', '>')
          .replaceAll('&quot;', '"')
          .replaceAll('&#39;', "'");
      return stripped.replaceAll(RegExp(r'\s+'), ' ').trim();
    }
  }

  String _wrapAsFullHtmlDocument(String bodyContent) {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="UTF-8">
    </head>
    <body>
      $bodyContent
    </body>
    </html>
    ''';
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
        _setQuillContentFromStoredValue(_initialMahiti);
        _mediaFiles = data?.vruttadetail?.filepath ?? [];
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

  String _getCurrentMahitiHtml() {
    if (!_isEditingMahiti && _initialMahiti.isNotEmpty) {
      return _initialMahiti;
    }
    final isQuillEmpty = _mahitiQuillController.document.toPlainText().trim().isEmpty;
    if (isQuillEmpty) {
      return _initialMahiti;
    }
    try {
      final quillFragmentHtml = delta_html.QuillDeltaToHtmlConverter(
        _mahitiQuillController.document.toDelta().toJson(),
        delta_html.ConverterOptions(
          converterOptions: delta_html.OpConverterOptions(
            inlineStylesFlag: true,
          ),
        ),
      ).convert();
      return _wrapAsFullHtmlDocument(quillFragmentHtml);
    } catch (e) {
      log("Error converting delta to HTML: $e");
      return _initialMahiti;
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
        if (!mounted) return;
        await _showUploadConfirmationDialog(picked);
      }
    } catch (e) {
      log("Error picking file: $e");
      Statics.showToast(Statics.getLabel('couldNotPickFileMsg'));
    }
  }

  Future<void> _showUploadConfirmationDialog(AppPickedFile picked) async {
    final isImg = _isImage(picked.name.isNotEmpty ? picked.name : picked.extension);
    final sizeKb = picked.sizeInBytes / 1024;
    final sizeStr = sizeKb > 1024 ? "${(sizeKb / 1024).toStringAsFixed(2)} MB" : "${sizeKb.toStringAsFixed(1)} KB";

    bool isUploading = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.cloud_upload_rounded, color: _saffron, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Statics.getLabel('UploadMedia'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (isImg && picked.file.existsSync())
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              picked.file,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: _warmBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getFileIcon(picked.extension),
                              size: 32,
                              color: _saffron,
                            ),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                picked.name.isNotEmpty ? picked.name : _getFileTypeDisplayName(picked.extension),
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$sizeStr${picked.wasCompressed ? ' (Compressed)' : ''}",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    Statics.getLabel('UploadMediaConfirm'),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
                  ),
                  if (isUploading) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: _saffron),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          Statics.getLabel('UploadingMedia', returnKey: true),
                          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isUploading ? null : () => Navigator.of(dialogCtx).pop(),
                  child: Text(
                    Statics.getLabel('Cancel', returnKey: true),
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _saffron,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isUploading
                      ? null
                      : () async {
                          bool isConnected = await Statics.isInternetConnected();
                          if (!isConnected) {
                            if (context.mounted) {
                              Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
                            }
                            return;
                          }

                          setDialogState(() => isUploading = true);

                          try {
                            final mahitiHtml = _getCurrentMahitiHtml();
                            final body = {
                              "EventID": int.parse(eventID.toString()),
                              "ModifiedBy": int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0"),
                              "mahiti": mahitiHtml,
                              "base64": picked.base64DataUrl,
                              "filepath": "",
                            };

                            final response = await Statics.saveEventVruttaForApp(json.encode(body));

                            if (!mounted) return;

                            final isSuccess = response.toLowerCase().contains("success") || response == "200" || response.toLowerCase().contains("saved");

                            if (isSuccess) {
                              Navigator.of(dialogCtx).pop();
                              Statics.showToast(Statics.getLabel('MediaUploadedSuccess'));
                              await _getVruttaList();
                            } else {
                              setDialogState(() => isUploading = false);
                              Statics.showToast(response.isNotEmpty ? response : Statics.getLabel('unableToCompleteProcess'));
                            }
                          } catch (e, stack) {
                            log("Upload media error: $e\n$stack");
                            if (mounted) {
                              setDialogState(() => isUploading = false);
                              Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
                            }
                          }
                        },
                  child: Text(Statics.getLabel('Submit', returnKey: true)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmAndDeleteMedia(MediaFiles media) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: Colors.red.shade700, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  Statics.getLabel('Delete'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            Statics.getLabel('DeleteMediaConfirm'),
            style: TextStyle(fontSize: 13.5, color: Colors.grey.shade800),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: Text(
                Statics.getLabel('Cancel', returnKey: true),
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: Text(Statics.getLabel('Delete')),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    bool isConnected = await Statics.isInternetConnected();
    if (!isConnected) {
      if (mounted) {
        Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
      }
      return;
    }

    setState(() => _isSaving = true);
    try {
      final result = await Statics.deleteEventVruttaMedia(
        eventID: int.parse(eventID.toString()),
        mediaID: media.pkid ?? 0,
      );

      if (!mounted) return;

      if (result.success) {
        setState(() {
          _mediaFiles.removeWhere((item) => (item.pkid != null && media.pkid != null && item.pkid == media.pkid) || (item.filepathname != null && item.filepathname == media.filepathname));
        });
        Statics.showToast(Statics.getLabel('MediaDeletedSuccess'));
        await _getVruttaList();
      } else {
        Statics.showToast(result.message.isNotEmpty ? result.message : Statics.getLabel('unableToCompleteProcess'));
      }
    } catch (e, stack) {
      log("Delete media error: $e\n$stack");
      if (mounted) {
        Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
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
      final mahitiHtml = _getCurrentMahitiHtml();

      final body = {
        "EventID": int.parse(eventID.toString()),
        "ModifiedBy": int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0"),
        "mahiti": mahitiHtml,
        "base64": "",
        "filepath": "",
      };

      final response = await Statics.saveEventVruttaForApp(json.encode(body));

      if (!mounted) return;

      final isSuccess = response.toLowerCase().contains("success") || response == "200" || response.toLowerCase().contains("saved");

      if (isSuccess) {
        Statics.showToast(Statics.getLabel('dataSavedSuccessfully'));
        setState(() {
          _isEditingMahiti = false;
        });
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

  void _showNamesDialog(String title, List<NamesModel>? names, {bool enableSelection = false}) {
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
            enableSelection: enableSelection,
            eventID: int.tryParse(eventID?.toString() ?? ''),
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

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String? value, {
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    if (value == null || value.trim().isEmpty) return const SizedBox.shrink();
    final content = Padding(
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
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: onTap != null ? FontWeight.w600 : FontWeight.w500,
                color: onTap != null ? _saffron : const Color(0xFF222222),
                decoration: onTap != null ? TextDecoration.underline : null,
                decorationColor: _saffron,
              ),
            ),
          ),
          if (onTap != null) const Icon(Icons.directions_rounded, size: 18, color: _saffron),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: content,
    );
  }

  Widget _buildCountRow({
    required String label,
    required int count,
    required Color color,
    required VoidCallback onEyeTap,
  }) {
    return Row(
      spacing: 8,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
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
        IconButton(
          icon: Icon(Icons.visibility_rounded, size: 18, color: _saffron),
          tooltip: Statics.getLabel('ViewMembers'),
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
    final venueLat = (details.lat?.trim().isNotEmpty == true) ? details.lat : _fallbackLat;
    final venueLng = (details.lng?.trim().isNotEmpty == true) ? details.lng : _fallbackLng;
    final hasCoords = Statics.parseCoordinates(venueLat, venueLng) != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 7),
        _buildInfoRow(Icons.event_rounded, "EventName", details.eventName),
        // _buildInfoRow(Icons.category_rounded, "प्रकार", details.eventType),
        _buildInfoRow(Icons.access_time_rounded, "eventDate", (details.eventdate ?? "")),
        _buildInfoRow(
          Icons.location_on_rounded,
          "Venue",
          details.venue,
          onTap: hasCoords ? () => Statics.openGoogleMapsDirections(lat: venueLat, lng: venueLng) : null,
        ),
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
            spacing: 8,
            children: [
              Icon(icon, size: 18, color: _saffron),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                ),
              ),
              if (1 == 0) ...[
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
              ]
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
          title: Statics.getLabel("expectedAttendees2"),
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
                _showNamesDialog(
                  "${Statics.getLabel("Apekshit")} - ${Statics.getLabel("sadbhavReportTable7")}",
                  all,
                  enableSelection: true,
                );
              },
            ),
            _buildCountRow(
              label: AttendanceStatus.present.label,
              count: apekshit?.totalPresentCnt ?? 0,
              color: Colors.green.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Apekshit")} - ${AttendanceStatus.present.label}",
                data.apekshitPresent,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: AttendanceStatus.half.label,
              count: apekshit?.totalHalfpresentCnt ?? 0,
              color: Colors.orange.shade800,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Apekshit")} - ${AttendanceStatus.half.label}",
                data.apekshitHalfpresent,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: "ConfirmationNo",
              count: apekshit?.totalAbsentCnt ?? 0,
              color: Colors.red.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Apekshit")} - ${AttendanceStatus.absent.label}",
                data.apekshitAbsent,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: AttendanceStatus.notSure.label,
              count: apekshit?.totalNotSureCnt ?? data.apekshitNotSure?.length ?? 0,
              color: AttendanceStatus.notSure.fgColor,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Apekshit")} - ${AttendanceStatus.notSure.label}",
                data.apekshitNotSure,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: AttendanceStatus.noResponse.label,
              count: apekshit?.noResponseCnt ?? 0,
              color: Colors.grey.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Apekshit")} - ${AttendanceStatus.noResponse.label}",
                data.apekshitnoResponse,
                enableSelection: true,
              ),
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
              ...?data.upasitExpected,
              ...?data.upasitPresent,
              ...?data.upasitHalfpresent,
              ...?data.upasitAbsent,
              ...?data.upasitNew,
              // ...?data.upasitNotSure,
              // ...?data.upasitnoResponse,
            ];
            _showNamesDialog(
              "${Statics.getLabel("Present")} - ${Statics.getLabel("allOnly")}",
              all,
              enableSelection: true,
            );
          },
          children: [
            _buildCountRow(
              label: "sadbhavReportTable7", //AttendanceStatus.expected.label,
              count: upasit?.totalExpected ?? 0,
              color: Colors.grey.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Present")} - ${Statics.getLabel("sadbhavReportTable7")}",
                data.upasitExpected,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: "Total",
              count: upasit?.totalUpasthitCnt ?? 0,
              color: _gold,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Present")} - ${Statics.getLabel("Total")}",
                data.totalUpasthitname,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: AttendanceStatus.present.label,
              count: upasit?.totalPresentCnt ?? 0,
              color: Colors.green.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Present")} - ${AttendanceStatus.present.label}",
                data.upasitPresent,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: AttendanceStatus.half.label,
              count: upasit?.totalHalfpresentCnt ?? 0,
              color: Colors.orange.shade800,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Present")} - ${AttendanceStatus.half.label}",
                data.upasitHalfpresent,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: AttendanceStatus.absent.label,
              count: upasit?.totalAbsentCnt ?? 0,
              color: Colors.red.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Present")} - ${AttendanceStatus.absent.label}",
                data.upasitAbsent,
                enableSelection: true,
              ),
            ),
            _buildCountRow(
              label: "NewLabel2",
              count: upasit?.totalNewJoinedCnt ?? 0,
              color: Colors.blue.shade700,
              onEyeTap: () => _showNamesDialog(
                "${Statics.getLabel("Present")} - ${Statics.getLabel("NewLabel2")}",
                data.upasitNew,
                enableSelection: true,
              ),
            ),
            /*_buildCountRow(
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
            ),*/
          ],
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  IconData _getFileIcon(String pathOrExt) {
    final lower = pathOrExt.toLowerCase();
    if (_isImage(lower)) return Icons.image_rounded;
    if (_isAudio(lower)) return Icons.audiotrack_rounded;
    if (lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.avi') || lower.endsWith('.mkv')) {
      return Icons.videocam_rounded;
    }
    if (lower.endsWith('.pdf')) return Icons.picture_as_pdf_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Widget _buildMediaItemCard(MediaFiles media, int index) {
    final filePath = media.filepathname ?? '';
    final fileUrl = _resolveFileUrl(filePath);
    final fileName = filePath.isNotEmpty ? filePath.split('/').last : 'Media ${index + 1}';
    final hasAudio = _isAudio(filePath);
    final hasImage = _isImage(filePath);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          if (hasAudio) ...[
            Expanded(
              child: DownloadPlayCell(
                pkid: media.pkid ?? int.tryParse(eventID.toString()) ?? 0,
                tablename: 'eventvrutta',
                remoteRelativePath: filePath,
                resolvedUrlForDiskCheck: fileUrl,
                title: fileName,
                showDeleteIcon: false,
                hasDatabaseTable: false,
              ),
            ),
          ] else if (hasImage) ...[
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _showGalleryDialog(fileUrl, fileName),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: CachedNetworkImage(
                        imageUrl: fileUrl,
                        width: 48,
                        height: 48,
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
                            fileName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _saffron,
                              decoration: TextDecoration.underline,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Statics.getLabel("tapToViewImage"),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.open_in_new, size: 16, color: _saffron),
                  ],
                ),
              ),
            ),
          ] else ...[
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openAnyaFile(
                  media.pkid ?? int.tryParse(eventID.toString()) ?? 0,
                  fileUrl,
                  "EventVrutta_${eventID}_${media.pkid ?? index}",
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _warmBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(_getFileIcon(filePath), size: 22, color: _saffron),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: _saffron,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _getFileTypeDisplayName(filePath),
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.open_in_new, size: 16, color: _saffron),
                  ],
                ),
              ),
            ),
          ],
          if (_canEdit) ...[
            const SizedBox(width: 4),
            IconButton(
              icon: Icon(Icons.delete_outline_rounded, color: Colors.red.shade600, size: 20),
              onPressed: () => _confirmAndDeleteMedia(media),
              tooltip: Statics.getLabel('Delete'),
            ),
          ],
        ],
      ),
    );
  }

  // 3. Bottom Part: Vruttadetail with Mahiti & Media
  Widget _buildVruttaDetailSection(Vruttadetail? vrutta) {
    final currentPlainText = _mahitiQuillController.document.toPlainText().trim();
    final initialPlainText = _htmlToPlainText(_initialMahiti);
    final bool isMahitiChanged = currentPlainText != initialPlainText;
    final bool canSave = _canEdit && (isMahitiChanged || _isEditingMahiti);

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
                        if (initialPlainText.isNotEmpty)
                          InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () async {
                              await Clipboard.setData(ClipboardData(text: initialPlainText));
                              if (context.mounted) {
                                Statics.showToast(Statics.getLabel('textCopiedToClipboard'));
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
                          _setQuillContentFromStoredValue(_initialMahiti);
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
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      quill.QuillSimpleToolbar(
                        configurations: quill.QuillSimpleToolbarConfigurations(
                          controller: _mahitiQuillController,
                          showFontFamily: false,
                          showFontSize: false,
                          showSubscript: false,
                          showSuperscript: false,
                          showSearchButton: false,
                          showClearFormat: false,
                          showCodeBlock: false,
                          showQuote: false,
                          showColorButton: false,
                          showBackgroundColorButton: false,
                          showAlignmentButtons: true,
                        ),
                      ),
                      const Divider(height: 1, thickness: 1),
                      Container(
                        height: 260,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: Scrollbar(
                          controller: _quillScrollController,
                          interactive: true,
                          thumbVisibility: true,
                          child: quill.QuillEditor.basic(
                            scrollController: _quillScrollController,
                            focusNode: _quillFocusNode,
                            configurations: quill.QuillEditorConfigurations(
                              controller: _mahitiQuillController,
                              placeholder: "${Statics.getLabel("VruttaDetailsValidationMessage")}...",
                              padding: EdgeInsets.zero,
                              expands: false,
                              scrollable: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: initialPlainText.isEmpty
                      ? Text(
                          Statics.getLabel("NoDataFound"),
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      : flutter_html.Html(
                          data: _initialMahiti,
                          style: {
                            "body": flutter_html.Style(
                              margin: flutter_html.Margins.zero,
                              padding: flutter_html.HtmlPaddings.zero,
                              fontSize: flutter_html.FontSize(14),
                            ),
                          },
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
                      const Icon(Icons.attachment_rounded, size: 18, color: _saffron),
                      const SizedBox(width: 6),
                      Text(
                        Statics.getLabel("eventMedia"),
                        style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.grey.shade800),
                      ),
                      if (_mediaFiles.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: _saffron.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "${_mediaFiles.length}",
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: _saffron),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (_canEdit && _mediaFiles.isEmpty)
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: _pickMediaFile,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add_circle, size: 14, color: _saffron),
                            const SizedBox(width: 4),
                            Text(
                              Statics.getLabel("AddButton", returnKey: true),
                              style: const TextStyle(fontSize: 12.5, color: _saffron, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 12),
              if (_mediaFiles.isNotEmpty) ...[
                ...List.generate(
                  _mediaFiles.length,
                  (index) => _buildMediaItemCard(_mediaFiles[index], index),
                ),
                if (_canEdit) ...[
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _saffron,
                      side: BorderSide(color: _saffron.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                    onPressed: _pickMediaFile,
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                    label: Text(
                      Statics.getLabel('AddMoreMedia'),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ] else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Statics.getLabel("NoMediaAttached"),
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                      ),
                      if (_canEdit)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _saffron,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: _pickMediaFile,
                          icon: const Icon(Icons.add, size: 14),
                          label: Text(
                            Statics.getLabel('AddMedia'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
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
            tooltip: Statics.getLabel('refresh'),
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
  final bool enableSelection;
  final int? eventID;

  const _NamesDialogContent({
    Key? key,
    required this.title,
    required this.list,
    required this.hasAnyReason,
    this.enableSelection = false,
    this.eventID,
  }) : super(key: key);

  @override
  State<_NamesDialogContent> createState() => _NamesDialogContentState();
}

class _NamesDialogContentState extends State<_NamesDialogContent> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final GlobalKey<FormState> _notiFormKey = GlobalKey<FormState>();
  final TextEditingController _msgController = TextEditingController();
  final Set<int> _selectedIndices = {};

  static const Color _saffron = Color(0xFF8600D4);
  static const Color _gold = Color(0xFF8620A8);
  static const Color _warmBg = Color(0xFFFCE5FF);

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _msgController.dispose();
    super.dispose();
  }

  bool get _isAllSelected => widget.list.isNotEmpty && _selectedIndices.length == widget.list.length;

  List<String> get _selectedMobiles =>
      _selectedIndices.where((i) => i >= 0 && i < widget.list.length).map((i) => (widget.list[i].mobileNumber ?? '').trim()).where((m) => m.isNotEmpty && m != 'null').toSet().toList();

  List<String> get _selectedSwayamsevakIDs => _selectedIndices
      .where((i) => i >= 0 && i < widget.list.length)
      .map((i) => widget.list[i].swayamsevakID?.toString().trim() ?? '')
      .where((id) => id.isNotEmpty && id != '0' && id != 'null')
      .toSet()
      .toList();

  void _toggleSelectAll(bool? value) {
    setState(() {
      _selectedIndices.clear();
      if (value == true) {
        for (int i = 0; i < widget.list.length; i++) {
          _selectedIndices.add(i);
        }
      }
    });
  }

  void _toggleIndex(int index, bool? value) {
    setState(() {
      if (value == true) {
        _selectedIndices.add(index);
      } else {
        _selectedIndices.remove(index);
      }
    });
  }

  void _sendSms() {
    final mobiles = _selectedMobiles;
    if (mobiles.isEmpty) {
      Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
      return;
    }
    launchUrl(Uri.parse("sms:${mobiles.join(',')}"));
  }

  void _showSendNotificationDialog() {
    final swIds = _selectedSwayamsevakIDs;
    if (swIds.isEmpty) {
      Statics.showToast(Statics.getLabel('selectAtLeastOneMemberMsg'));
      return;
    }
    bool isSending = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Row(
                children: [
                  Icon(Icons.notifications_active, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Statics.getLabel('SendNotification', returnKey: true),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: Form(
                key: _notiFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${Statics.getLabel("SelectedMembers")}: ${swIds.length}",
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _msgController,
                      maxLength: 200,
                      maxLines: 4,
                      minLines: 2,
                      enabled: !isSending,
                      decoration: InputDecoration(
                        labelText: Statics.getLabel('MessageOnly'),
                        hintText: Statics.getLabel('MessageOnlyHint'),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        alignLabelWithHint: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return Statics.getLabel('enterMessageValidation');
                        }
                        if (value.trim().characters.length > 200) {
                          return Statics.getLabel('enterMessageValidation200');
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: isSending ? null : () => Navigator.pop(dialogContext),
                  child: Text(Statics.getLabel('Cancel', returnKey: true)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSending
                      ? null
                      : () async {
                          if (!_notiFormKey.currentState!.validate()) {
                            return;
                          }
                          final isConnected = await Statics.isInternetConnected();
                          if (!isConnected) {
                            if (mounted) {
                              Statics.showMessageDialog(context, Statics.getLabel('internetNotConnected'));
                            }
                            return;
                          }
                          final messageText = _msgController.text.trim();
                          setDialogState(() {
                            isSending = true;
                          });

                          final modifiedBy = int.tryParse(Statics.userDetails["userID"]?.toString() ?? "0") ?? 0;
                          final result = await Statics.sendEventNotiToSwayamsevak(
                            modifiedBy: modifiedBy,
                            swayamsevakids: swIds.join(','),
                            text: messageText,
                            eventID: widget.eventID ?? 0,
                          );

                          if (ctx.mounted) {
                            setDialogState(() {
                              isSending = false;
                            });
                          }

                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext);
                          }

                          if (result.success) {
                            _msgController.clear();
                            Statics.showToast(Statics.getLabel("notificationSuccess"));
                          } else if (mounted) {
                            Statics.showErrorDialog(context, Statics.getLabel('unableToCompleteProcess'));
                          }
                        },
                  child: isSending
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(Statics.getLabel('Send', returnKey: true)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const double colCheckbox = 32.0;
    const double colIndex = 36.0;
    const double colName = 145.0;
    const double colDaayitva = 120.0;
    const double colMobile = 115.0;
    const double colReason = 130.0;
    const double gap = 8.0;

    final double totalWidth =
        20.0 + (widget.enableSelection ? (colCheckbox + gap) : 0.0) + colIndex + gap + colName + (widget.hasAnyReason ? (gap + colReason) : 0.0) + gap + colDaayitva + gap + colMobile;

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
              if (widget.enableSelection && _selectedIndices.isNotEmpty) ...[
                const SizedBox(width: 4),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert, color: _saffron),
                  onSelected: (value) {
                    if (value == 'SendSMS') {
                      _sendSms();
                    } else if (value == 'SendNotification') {
                      _showSendNotificationDialog();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      value: 'SendSMS',
                      child: ListTile(
                        leading: const Icon(Icons.sms),
                        title: Text(Statics.getLabel('SendSMS')),
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'SendNotification',
                      child: ListTile(
                        leading: const Icon(Icons.notifications),
                        title: Text(Statics.getLabel('SendNotification', returnKey: true)),
                      ),
                    ),
                  ],
                ),
              ],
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
                                  if (widget.enableSelection) ...[
                                    SizedBox(
                                      width: colCheckbox,
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: Checkbox(
                                          value: _isAllSelected,
                                          activeColor: _saffron,
                                          checkColor: Colors.white,
                                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          onChanged: _toggleSelectAll,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: gap),
                                  ],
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
                                              if (widget.enableSelection) ...[
                                                SizedBox(
                                                  width: colCheckbox,
                                                  child: SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child: Checkbox(
                                                      value: _selectedIndices.contains(i),
                                                      activeColor: _saffron,
                                                      checkColor: Colors.white,
                                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                      onChanged: (val) => _toggleIndex(i, val),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: gap),
                                              ],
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
                                              const SizedBox(width: gap),
                                              SizedBox(
                                                width: colDaayitva,
                                                child: Text(
                                                  Statics.getLabel(widget.list[i].dname ?? '--', returnKey: true),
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
            if (widget.enableSelection && _selectedIndices.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _saffron,
                        side: BorderSide(color: _saffron.withValues(alpha: 0.6)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      ),
                      onPressed: _sendSms,
                      icon: const Icon(Icons.sms, size: 17),
                      label: Text(
                        Statics.getLabel('SendSMS'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _saffron,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      ),
                      onPressed: _showSendNotificationDialog,
                      icon: const Icon(Icons.notifications_active, size: 17),
                      label: Text(
                        Statics.getLabel('SendNotification', returnKey: true),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
