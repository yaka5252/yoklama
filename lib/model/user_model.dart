// ignore_for_file: public_member_api_docs, sort_constructors_first

class UserModel {
  String? name;
  String? id;
  String mail;
  String? derece;
  UserModel({
    required this.name,
    required this.mail,
    required this.id,
    required this.derece,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'id': id,
      "mail": mail,
      "derece": derece,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'],
      mail: map["mail"],
      id: map['id'],
      derece: map['derece'],
    );
  }

  @override
  String toString() {
    // TODO: implement toString
    return "UserModel(name: $name, id: $id, mail: $mail,derece:$derece)";
  }
}
