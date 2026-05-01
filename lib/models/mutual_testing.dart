class MutualTesting {
  final int? id;
  final int myAppId;
  final int developerId;
  final bool screenshotSent;
  final String? screenshotSentDate;
  final String? lastScreenshotDate;

  MutualTesting({
    this.id,
    required this.myAppId,
    required this.developerId,
    this.screenshotSent = false,
    this.screenshotSentDate,
    this.lastScreenshotDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'my_app_id': myAppId,
      'developer_id': developerId,
      'screenshot_sent': screenshotSent ? 1 : 0,
      'screenshot_sent_date': screenshotSentDate,
      'last_screenshot_date': lastScreenshotDate,
    };
  }

  factory MutualTesting.fromMap(Map<String, dynamic> map) {
    return MutualTesting(
      id: map['id'],
      myAppId: map['my_app_id'],
      developerId: map['developer_id'],
      screenshotSent: map['screenshot_sent'] == 1,
      screenshotSentDate: map['screenshot_sent_date'],
      lastScreenshotDate: map['last_screenshot_date'],
    );
  }

  MutualTesting copyWith({
    int? id,
    int? myAppId,
    int? developerId,
    bool? screenshotSent,
    String? screenshotSentDate,
    String? lastScreenshotDate,
  }) {
    return MutualTesting(
      id: id ?? this.id,
      myAppId: myAppId ?? this.myAppId,
      developerId: developerId ?? this.developerId,
      screenshotSent: screenshotSent ?? this.screenshotSent,
      screenshotSentDate: screenshotSentDate ?? this.screenshotSentDate,
      lastScreenshotDate: lastScreenshotDate ?? this.lastScreenshotDate,
    );
  }
}
