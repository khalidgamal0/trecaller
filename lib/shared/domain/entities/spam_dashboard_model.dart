import 'package:flutter/foundation.dart';

class SpamReportModel {
  const SpamReportModel({
    required this.id,
    required this.phoneNumber,
    required this.contactName,
    required this.timeLabel,
    required this.isBlocked,
    required this.spamType,
  });

  final String id;
  final String phoneNumber;
  final String contactName;
  final String timeLabel;
  final bool isBlocked;
  final String spamType;

  factory SpamReportModel.fromJson(Map<String, dynamic> json) {
    debugPrint('📦 [SpamReportModel] raw=$json');
    return SpamReportModel(
      id: (json['id'] ?? json['report_id'] ?? '').toString(),
      phoneNumber:
          (json['phone_number'] ?? json['phone'] ?? '').toString(),
      contactName:
          (json['contact_name'] ?? json['name'] ?? json['phone_number'] ?? '')
              .toString(),
      timeLabel:
          (json['time_label'] ?? json['time'] ?? '').toString(),
      isBlocked: (json['is_blocked'] ?? json['blocked'] ?? false) as bool,
      spamType:
          (json['spam_type'] ?? json['type'] ?? 'manual').toString(),
    );
  }
}

class SpamDashboardModel {
  const SpamDashboardModel({
    required this.totalBlocked,
    required this.autoBlocked,
    required this.manualBlocked,
    required this.recentReports,
  });

  final int totalBlocked;
  final int autoBlocked;
  final int manualBlocked;
  final List<SpamReportModel> recentReports;

  factory SpamDashboardModel.fromJson(Map<String, dynamic> json) {
    debugPrint('📦 [SpamDashboardModel] raw=$json');
    final stats = json['stats'] as Map<String, dynamic>? ?? {};
    final total = (stats['total'] ?? 0) as int;
    final auto = (stats['auto'] ?? 0) as int;
    final manual = (stats['manual'] ?? 0) as int;
    final reports = (json['recent_reports'] as List<dynamic>?)
            ?.map((e) =>
                SpamReportModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    return SpamDashboardModel(
      totalBlocked: total,
      autoBlocked: auto,
      manualBlocked: manual,
      recentReports: reports,
    );
  }

  factory SpamDashboardModel.empty() => const SpamDashboardModel(
        totalBlocked: 0,
        autoBlocked: 0,
        manualBlocked: 0,
        recentReports: [],
      );
}
