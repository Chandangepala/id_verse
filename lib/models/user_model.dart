import 'dart:convert';

class UserModel {
  String id;
  String firstName;
  String lastName;
  String fatherName;
  String mobileNumber;
  String address;
  String email;
  DateTime dob;
  String? profileImagePath;
  String? bloodGroup;
  String? emergencyContact;
  String? organization;
  DateTime issueDate;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.fatherName,
    required this.mobileNumber,
    required this.address,
    required this.email,
    required this.dob,
    this.profileImagePath,
    this.bloodGroup,
    this.emergencyContact,
    this.organization,
    required this.issueDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'fatherName': fatherName,
      'mobileNumber': mobileNumber,
      'address': address,
      'email': email,
      'dob': dob.toIso8601String(),
      'profileImagePath': profileImagePath,
      'bloodGroup': bloodGroup,
      'emergencyContact': emergencyContact,
      'organization': organization,
      'issueDate': issueDate.toIso8601String(),
    };
  }

  // Lighter map for QR code (excludes local image path)
  Map<String, dynamic> toQrMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'fatherName': fatherName,
      'mobileNumber': mobileNumber,
      'address': address,
      'email': email,
      'dob': dob.toIso8601String(),
      'profileImagePath': profileImagePath,
      'bloodGroup': bloodGroup,
      'emergencyContact': emergencyContact,
      'organization': organization,
      'issueDate': issueDate.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      fatherName: map['fatherName'] ?? '',
      mobileNumber: map['mobileNumber'] ?? '',
      address: map['address'] ?? '',
      email: map['email'] ?? '',
      dob: DateTime.parse(map['dob']),
      profileImagePath: map['profileImagePath'],
      bloodGroup: map['bloodGroup'],
      emergencyContact: map['emergencyContact'],
      organization: map['organization'],
      issueDate: DateTime.parse(map['issueDate']),
    );
  }

  String toJson() => json.encode(toMap());
  String toQrJson() => json.encode(toQrMap());

  factory UserModel.fromJson(String source) => UserModel.fromMap(json.decode(source));
}
