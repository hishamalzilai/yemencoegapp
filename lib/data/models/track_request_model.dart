class TrackRequestModel {
  final String trackingId;
  final String fullName;
  final String aidType;
  final String status;
  final String statusText;
  final String? notes;
  final String createdAt;
  final String updatedAt;

  TrackRequestModel({
    required this.trackingId,
    required this.fullName,
    required this.aidType,
    required this.status,
    required this.statusText,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TrackRequestModel.fromJson(Map<String, dynamic> json) {
    return TrackRequestModel(
      trackingId: json['trackingId'] ?? '',
      fullName: json['fullName'] ?? '',
      aidType: json['aidType'] ?? '',
      status: json['status'] ?? '',
      statusText: json['statusText'] ?? '',
      notes: json['notes'],
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }
}
