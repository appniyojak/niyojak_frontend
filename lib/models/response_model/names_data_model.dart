class DataDetailsGroup {
  final String groupType;
  final List<DataDetails> items;

  DataDetailsGroup({required this.groupType, required this.items});
}

class DataDetails {
  String? value;
  String? name;
  String? mobile;
  int? id;
  String? vdate;
  String? type;
  int? isnew;
  String? daayitvaName;
  String? daayitvalevel;
  String? sthar;

  DataDetails({this.value, this.name, this.mobile, this.id, this.vdate, this.type, this.isnew, this.daayitvaName, this.daayitvalevel, this.sthar});

  DataDetails.fromJson(Map<String, dynamic> json) {
    value = json['Value'];
    name = json['name'];
    mobile = json['mobile'];
    id = json['id'];
    vdate = json['vdate'];
    type = json['Type'];
    isnew = json['isnew'] ?? 0;
    daayitvaName = json['DaayitvaName'];
    daayitvalevel = json['Daayitvalevel'];
    sthar = json['sthar'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Value'] = this.value;
    data['name'] = this.name;
    data['mobile'] = this.mobile;
    data['id'] = this.id;
    data['vdate'] = this.vdate;
    data['Type'] = this.type;
    data['isnew'] = this.isnew;
    data['DaayitvaName'] = this.daayitvaName;
    data['Daayitvalevel'] = this.daayitvalevel;
    data['sthar'] = this.sthar;
    return data;
  }
}
