class SignUpModel {
  String? email;
  String? password;
  String? name;
  String? gender;

  SignUpModel({this.email, this.password, this.name, this.gender});

  SignUpModel.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    password = json['password'];
    name = json['name'];
    gender = json['gender'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['email'] = this.email;
    data['password'] = this.password;
    data['name'] = this.name;
    data['gender'] = this.gender;
    return data;
  }
}