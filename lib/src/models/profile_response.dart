class ProfileResponse {
  int? status;
  Data? data;

  ProfileResponse({this.status, this.data});

  ProfileResponse.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['status'] = this.status;
    data['data'] = this.data?.toJson();
    return data;
  }
}

class Data {
  String? name;
  String? email;

  Data({this.name, this.email});

  Data.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['name'] = this.name;
    data['email'] = this.email;
    return data;
  }
}
