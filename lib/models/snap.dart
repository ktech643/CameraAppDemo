class Snap {
	final String id;
	final String fromUserId;
	final String toUserId;
	final String mediaUrl;
	final String mediaType; // 'photo' or 'video'
	final DateTime createdAt;

	Snap({
		required this.id,
		required this.fromUserId,
		required this.toUserId,
		required this.mediaUrl,
		required this.mediaType,
		required this.createdAt,
	});

	Map<String, dynamic> toJson() => {
		'id': id,
		'fromUserId': fromUserId,
		'toUserId': toUserId,
		'mediaUrl': mediaUrl,
		'mediaType': mediaType,
		'createdAt': createdAt.millisecondsSinceEpoch,
	};

	factory Snap.fromJson(Map<String, dynamic> json) => Snap(
		id: json['id'] as String,
		fromUserId: json['fromUserId'] as String,
		toUserId: json['toUserId'] as String,
		mediaUrl: json['mediaUrl'] as String,
		mediaType: json['mediaType'] as String,
		createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
	);
}