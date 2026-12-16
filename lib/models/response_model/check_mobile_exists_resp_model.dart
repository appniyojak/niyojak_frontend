import '../../providers/bals.dart';
import '../../utils/globals.dart';
import 'get_vasti_data_by_id_model.dart';

class CheckMobileNoExistsRespModel {
  String? status;
  String? message;
  int? issajjan;
  int? isanya;
  int? isswayamsevak;
  int? isdublicate;
  int? isoutside;
  Vastisarsajjanshakti? sajjan;
  VastisarAnyaprabhavilokam? annya;
  SwayamsevakBAL? swayamsevakBasicInfo;

  CheckMobileNoExistsRespModel({
    this.status,
    this.message,
    this.issajjan,
    this.isanya,
    this.isswayamsevak,
    this.isdublicate,
    this.isoutside,
    this.sajjan,
    this.annya,
    this.swayamsevakBasicInfo,
  });

  bool get hasSajjan => issajjan == 1 || sajjan != null;

  bool get hasAnya => isanya == 1 || annya != null;

  bool get hasSwayamsevak => isswayamsevak == 1 || swayamsevakBasicInfo != null;

  bool get hasAnyMatch => hasSajjan || hasAnya || hasSwayamsevak || isdublicate == 1;

  static Map<String, dynamic>? _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is List && raw.isNotEmpty) {
      final first = raw.first;
      if (first is Map<String, dynamic>) return first;
      if (first is Map) return Map<String, dynamic>.from(first);
    }
    return null;
  }

  factory CheckMobileNoExistsRespModel.fromJson(Map<String, dynamic> json) {
    final sajjanMap = _asMap(json['sajjan']);
    final annyaMap = _asMap(json['annya']);
    final swMap = _asMap(json['SwayamsevakBasicInfo']);

    return CheckMobileNoExistsRespModel(
      status: json['Status']?.toString(),
      message: json['Message']?.toString(),
      issajjan: intParser(json['issajjan']),
      isanya: intParser(json['isanya']),
      isswayamsevak: intParser(json['isswayamsevak']),
      isdublicate: intParser(json['isdublicate']),
      isoutside: intParser(json['isoutside']),
      sajjan: sajjanMap != null ? Vastisarsajjanshakti.fromJson(sajjanMap) : null,
      annya: annyaMap != null ? VastisarAnyaprabhavilokam.fromJson(annyaMap) : null,
      swayamsevakBasicInfo: swMap != null ? SwayamsevakBAL.fromJson(swMap) : null,
    );
  }
}
