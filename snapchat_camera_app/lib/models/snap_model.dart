import 'package:cloud_firestore/cloud_firestore.dart';

enum SnapType { photo, video }

enum SnapStatus { sent, delivered, viewed, expired }

class SnapModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String mediaUrl;
  final SnapType type;
  final SnapStatus status;
  final DateTime createdAt;
  final DateTime? viewedAt;
  final DateTime? expiresAt;
  final int durationSeconds; // For videos and view timer
  final String? caption;
  final bool hasFilter;
  final String? filterType;

  const SnapModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.mediaUrl,
    required this.type,
    required this.status,
    required this.createdAt,
    this.viewedAt,
    this.expiresAt,
    this.durationSeconds = 10,
    this.caption,
    this.hasFilter = false,
    this.filterType,
  });

  factory SnapModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SnapModel(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      receiverId: data['receiverId'] ?? '',
      mediaUrl: data['mediaUrl'] ?? '',
      type: SnapType.values.firstWhere(
        (e) => e.toString() == 'SnapType.${data['type']}',
        orElse: () => SnapType.photo,
      ),
      status: SnapStatus.values.firstWhere(
        (e) => e.toString() == 'SnapStatus.${data['status']}',
        orElse: () => SnapStatus.sent,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      viewedAt: data['viewedAt'] != null 
          ? (data['viewedAt'] as Timestamp).toDate() 
          : null,
      expiresAt: data['expiresAt'] != null 
          ? (data['expiresAt'] as Timestamp).toDate() 
          : null,
      durationSeconds: data['durationSeconds'] ?? 10,
      caption: data['caption'],
      hasFilter: data['hasFilter'] ?? false,
      filterType: data['filterType'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'mediaUrl': mediaUrl,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'createdAt': Timestamp.fromDate(createdAt),
      'viewedAt': viewedAt != null ? Timestamp.fromDate(viewedAt!) : null,
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
      'durationSeconds': durationSeconds,
      'caption': caption,
      'hasFilter': hasFilter,
      'filterType': filterType,
    };
  }

  SnapModel copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? mediaUrl,
    SnapType? type,
    SnapStatus? status,
    DateTime? createdAt,
    DateTime? viewedAt,
    DateTime? expiresAt,
    int? durationSeconds,
    String? caption,
    bool? hasFilter,
    String? filterType,
  }) {
    return SnapModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      viewedAt: viewedAt ?? this.viewedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      caption: caption ?? this.caption,
      hasFilter: hasFilter ?? this.hasFilter,
      filterType: filterType ?? this.filterType,
    );
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  bool get isViewed => status == SnapStatus.viewed;
}