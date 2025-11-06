class AdminSettingsModel {
  final String adminPassword;
  final String systemName;
  final String systemVersion;
  final bool maintenanceMode;
  final int sessionTimeoutMinutes;
  final bool enableNotifications;
  final bool enableAnalytics;
  final String? primaryColor;
  final String? appLogoUrl;
  final String? appTitle;
  final String logoDisplayMode;
  final String? homeScreenTitle;
  final String? homeScreenSubtitle;
  final DateTime lastUpdated;
  final String updatedBy;

  AdminSettingsModel({
    required this.adminPassword,
    this.systemName = 'Insurance Admin Panel',
    this.systemVersion = '1.0.0',
    this.maintenanceMode = false,
    this.sessionTimeoutMinutes = 30,
    this.enableNotifications = true,
    this.enableAnalytics = true,
    this.primaryColor,
    this.appLogoUrl,
    this.appTitle,
    this.logoDisplayMode = 'text_only',
    this.homeScreenTitle,
    this.homeScreenSubtitle,
    required this.lastUpdated,
    required this.updatedBy,
  });

  // Default settings for new installations
  factory AdminSettingsModel.defaultSettings() {
    return AdminSettingsModel(
      adminPassword: 'admin', // Default password
      systemName: 'Insurance Admin Panel',
      systemVersion: '1.0.0',
      maintenanceMode: false,
      sessionTimeoutMinutes: 30,
      enableNotifications: true,
      enableAnalytics: true,
      primaryColor: '#D32F2F', // Red primary color
      appLogoUrl: null,
      appTitle: 'AMTPL',
      logoDisplayMode: 'text_only',
      homeScreenTitle: 'Welcome to AMTPL Insurance',
      homeScreenSubtitle: 'Your trusted insurance partner',
      lastUpdated: DateTime.now(),
      updatedBy: 'system',
    );
  }

  // Copy with method for updates
  AdminSettingsModel copyWith({
    String? adminPassword,
    String? systemName,
    String? systemVersion,
    bool? maintenanceMode,
    int? sessionTimeoutMinutes,
    bool? enableNotifications,
    bool? enableAnalytics,
    String? primaryColor,
    String? appLogoUrl,
    String? appTitle,
    String? logoDisplayMode,
    String? homeScreenTitle,
    String? homeScreenSubtitle,
    DateTime? lastUpdated,
    String? updatedBy,
  }) {
    return AdminSettingsModel(
      adminPassword: adminPassword ?? this.adminPassword,
      systemName: systemName ?? this.systemName,
      systemVersion: systemVersion ?? this.systemVersion,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      sessionTimeoutMinutes: sessionTimeoutMinutes ?? this.sessionTimeoutMinutes,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      enableAnalytics: enableAnalytics ?? this.enableAnalytics,
      primaryColor: primaryColor ?? this.primaryColor,
      appLogoUrl: appLogoUrl ?? this.appLogoUrl,
      appTitle: appTitle ?? this.appTitle,
      logoDisplayMode: logoDisplayMode ?? this.logoDisplayMode,
      homeScreenTitle: homeScreenTitle ?? this.homeScreenTitle,
      homeScreenSubtitle: homeScreenSubtitle ?? this.homeScreenSubtitle,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'adminPassword': adminPassword,
      'systemName': systemName,
      'systemVersion': systemVersion,
      'maintenanceMode': maintenanceMode,
      'sessionTimeoutMinutes': sessionTimeoutMinutes,
      'enableNotifications': enableNotifications,
      'enableAnalytics': enableAnalytics,
      'primaryColor': primaryColor,
      'appLogoUrl': appLogoUrl,
      'appTitle': appTitle,
      'logoDisplayMode': logoDisplayMode,
      'homeScreenTitle': homeScreenTitle,
      'homeScreenSubtitle': homeScreenSubtitle,
      'lastUpdated': lastUpdated.toIso8601String(),
      'updatedBy': updatedBy,
    };
  }

  // Create from Firestore map
  factory AdminSettingsModel.fromMap(Map<String, dynamic> map) {
    return AdminSettingsModel(
      adminPassword: map['adminPassword'] ?? 'admin',
      systemName: map['systemName'] ?? 'Insurance Admin Panel',
      systemVersion: map['systemVersion'] ?? '1.0.0',
      maintenanceMode: map['maintenanceMode'] ?? false,
      sessionTimeoutMinutes: map['sessionTimeoutMinutes'] ?? 30,
      enableNotifications: map['enableNotifications'] ?? true,
      enableAnalytics: map['enableAnalytics'] ?? true,
      primaryColor: map['primaryColor'],
      appLogoUrl: map['appLogoUrl'],
      appTitle: map['appTitle'],
      logoDisplayMode: map['logoDisplayMode'] ?? 'text_only',
      homeScreenTitle: map['homeScreenTitle'],
      homeScreenSubtitle: map['homeScreenSubtitle'],
      lastUpdated: DateTime.parse(map['lastUpdated'] ?? DateTime.now().toIso8601String()),
      updatedBy: map['updatedBy'] ?? 'system',
    );
  }

  @override
  String toString() {
    return 'AdminSettingsModel(systemName: $systemName, version: $systemVersion, maintenanceMode: $maintenanceMode)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdminSettingsModel &&
        other.adminPassword == adminPassword &&
        other.systemName == systemName &&
        other.systemVersion == systemVersion &&
        other.maintenanceMode == maintenanceMode &&
        other.sessionTimeoutMinutes == sessionTimeoutMinutes &&
        other.enableNotifications == enableNotifications &&
        other.enableAnalytics == enableAnalytics &&
        other.primaryColor == primaryColor &&
        other.appLogoUrl == appLogoUrl &&
        other.appTitle == appTitle &&
        other.logoDisplayMode == logoDisplayMode &&
        other.homeScreenTitle == homeScreenTitle &&
        other.homeScreenSubtitle == homeScreenSubtitle &&
        other.lastUpdated == lastUpdated &&
        other.updatedBy == updatedBy;
  }

  @override
  int get hashCode {
    return adminPassword.hashCode ^
        systemName.hashCode ^
        systemVersion.hashCode ^
        maintenanceMode.hashCode ^
        sessionTimeoutMinutes.hashCode ^
        enableNotifications.hashCode ^
        enableAnalytics.hashCode ^
        primaryColor.hashCode ^
        appLogoUrl.hashCode ^
        appTitle.hashCode ^
        logoDisplayMode.hashCode ^
        homeScreenTitle.hashCode ^
        homeScreenSubtitle.hashCode ^
        lastUpdated.hashCode ^
        updatedBy.hashCode;
  }
}
