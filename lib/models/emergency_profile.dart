class EmergencyContact {
  final String name;
  final String phone;
  final String relation;

  EmergencyContact({
    required this.name,
    required this.phone,
    required this.relation,
  });

  Map<String, String> toMap() => {
    'name': name,
    'phone': phone,
    'relation': relation,
  };

  factory EmergencyContact.fromMap(Map<String, String> map) =>
      EmergencyContact(
        name: map['name'] ?? '',
        phone: map['phone'] ?? '',
        relation: map['relation'] ?? '',
      );
}

class EmergencyProfile {
  final String fullName;
  final String bloodGroup;
  final String dateOfBirth;
  final List<String> allergies;
  final List<String> medications;
  final List<String> conditions;
  final List<EmergencyContact> contacts;
  final String notes;

  EmergencyProfile({
    required this.fullName,
    required this.bloodGroup,
    required this.dateOfBirth,
    required this.allergies,
    required this.medications,
    required this.conditions,
    required this.contacts,
    required this.notes,
  });

  bool get isEmpty => fullName.isEmpty && bloodGroup.isEmpty;

  /// Encodes the profile into a compact QR-friendly string
  String toQrString() {
    final buffer = StringBuffer();
    buffer.writeln('FIRSTAID+');
    if (fullName.isNotEmpty) buffer.writeln('NAME:$fullName');
    if (bloodGroup.isNotEmpty) buffer.writeln('BLOOD:$bloodGroup');
    if (dateOfBirth.isNotEmpty) buffer.writeln('DOB:$dateOfBirth');
    if (allergies.isNotEmpty) buffer.writeln('ALLERGIES:${allergies.join(', ')}');
    if (medications.isNotEmpty) buffer.writeln('MEDS:${medications.join(', ')}');
    if (conditions.isNotEmpty) buffer.writeln('CONDITIONS:${conditions.join(', ')}');
    for (final c in contacts) {
      buffer.writeln('EMERGENCY:${c.name} (${c.relation}) ${c.phone}');
    }
    if (notes.isNotEmpty) buffer.writeln('NOTES:$notes');
    return buffer.toString().trim();
  }

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'bloodGroup': bloodGroup,
    'dateOfBirth': dateOfBirth,
    'allergies': allergies,
    'medications': medications,
    'conditions': conditions,
    'contacts': contacts
        .map((c) => c.toMap())
        .toList(),
    'notes': notes,
  };

  factory EmergencyProfile.empty() => EmergencyProfile(
    fullName: '',
    bloodGroup: '',
    dateOfBirth: '',
    allergies: [],
    medications: [],
    conditions: [],
    contacts: [],
    notes: '',
  );

  factory EmergencyProfile.fromJson(Map<String, dynamic> json) =>
      EmergencyProfile(
        fullName: json['fullName'] ?? '',
        bloodGroup: json['bloodGroup'] ?? '',
        dateOfBirth: json['dateOfBirth'] ?? '',
        allergies: List<String>.from(json['allergies'] ?? []),
        medications: List<String>.from(json['medications'] ?? []),
        conditions: List<String>.from(json['conditions'] ?? []),
        contacts: (json['contacts'] as List<dynamic>? ?? [])
            .map((c) => EmergencyContact.fromMap(Map<String, String>.from(c)))
            .toList(),
        notes: json['notes'] ?? '',
      );
}