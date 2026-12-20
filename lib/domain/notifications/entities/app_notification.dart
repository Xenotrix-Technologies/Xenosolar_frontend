class AppNotification {
  final String? notificationId;
  final String? title;
  final String? body;
  final String? menuId;
  final String? userDetailsId;
  final String? isRead;
  final String? createdAt;
  final String? deleteStatus;
  final String? masterId;
  final String? followupId;
  final String? redirectId;
  final dynamic additionalData;
  final String? titleNew;
  final String? bodyNew;
  final String? customerId;

  const AppNotification({
    this.notificationId,
    this.title,
    this.body,
    this.menuId,
    this.userDetailsId,
    this.isRead,
    this.createdAt,
    this.deleteStatus,
    this.masterId,
    this.followupId,
    this.redirectId,
    this.additionalData,
    this.titleNew,
    this.bodyNew,
    this.customerId,
  });

  AppNotification copyWith({
    String? notificationId,
    String? title,
    String? body,
    String? menuId,
    String? userDetailsId,
    String? isRead,
    String? createdAt,
    String? deleteStatus,
    String? masterId,
    String? followupId,
    String? redirectId,
    dynamic additionalData,
    String? titleNew,
    String? bodyNew,
    String? customerId,
  }) {
    return AppNotification(
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      body: body ?? this.body,
      menuId: menuId ?? this.menuId,
      userDetailsId: userDetailsId ?? this.userDetailsId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      deleteStatus: deleteStatus ?? this.deleteStatus,
      masterId: masterId ?? this.masterId,
      followupId: followupId ?? this.followupId,
      redirectId: redirectId ?? this.redirectId,
      additionalData: additionalData ?? this.additionalData,
      titleNew: titleNew ?? this.titleNew,
      bodyNew: bodyNew ?? this.bodyNew,
      customerId: customerId ?? this.customerId,
    );
  }
}
