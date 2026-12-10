class SwayamsevakNivasSthanCountModel {
  String? status;
  String? message;
  int profile;
  int sarveyavg;
  int totalSwayamsevaks;
  int noDaayitva;
  int hasDaayitva;
  int sangatan;
  int jagran;
  int gatividhiAndAayaam;
  int restall;
  int totaljoinrss;
  int swayamsevakCnt;
  int recordCreated;
  int joinRssRestall;
  int total;
  int sanstha;
  int vaytkigat;
  int anya;

  SwayamsevakNivasSthanCountModel({
    this.status,
    this.message,
    this.profile = 0,
    this.sarveyavg = 0,
    this.totalSwayamsevaks = 0,
    this.noDaayitva = 0,
    this.hasDaayitva = 0,
    this.sangatan = 0,
    this.jagran = 0,
    this.gatividhiAndAayaam = 0,
    this.restall = 0,
    this.totaljoinrss = 0,
    this.swayamsevakCnt = 0,
    this.recordCreated = 0,
    this.joinRssRestall = 0,
    this.total = 0,
    this.sanstha = 0,
    this.vaytkigat = 0,
    this.anya = 0,
  });

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  factory SwayamsevakNivasSthanCountModel.fromJson(Map<String, dynamic> json) {
    return SwayamsevakNivasSthanCountModel(
      status: json['Status']?.toString(),
      message: json['Message']?.toString(),
      profile: _toInt(json['profile']),
      sarveyavg: _toInt(json['sarveyavg']),
      totalSwayamsevaks: _toInt(json['totalSwayamsevaks']),
      noDaayitva: _toInt(json['NoDaayitva']),
      hasDaayitva: _toInt(json['HasDaayitva']),
      sangatan: _toInt(json['sangatan']),
      jagran: _toInt(json['jagran']),
      gatividhiAndAayaam: _toInt(json['GatividhiandAayaam']),
      restall: _toInt(json['restall']),
      totaljoinrss: _toInt(json['totaljoinrss']),
      swayamsevakCnt: _toInt(json['SwayamsevakCnt']),
      recordCreated: _toInt(json['RecordCreated']),
      joinRssRestall: _toInt(json['Restall']),
      total: _toInt(json['total']),
      sanstha: _toInt(json['sanstha']),
      vaytkigat: _toInt(json['vaytkigat']),
      anya: _toInt(json['anya']),
    );
  }
}
