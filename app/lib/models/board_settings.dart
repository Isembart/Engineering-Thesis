class BoardSettings {
  final int? boardId;
  final int scansPerSend;
  final int wifiScanTimeMs;
  final int bluetoothScanTimeMs;
  final int wifiChannelScanTimeMs;
  final int minimalEncounterCount;
  final int minRssi;
  final int minRssiBle;

  const BoardSettings({
    this.boardId,
    required this.scansPerSend,
    required this.wifiScanTimeMs,
    required this.bluetoothScanTimeMs,
    required this.wifiChannelScanTimeMs,
    required this.minimalEncounterCount,
    required this.minRssi,
    required this.minRssiBle,
  });

  /// Same defaults as the board firmware (`board/lib/board_settings/src/board_settings.h`).
  factory BoardSettings.defaults() {
    return const BoardSettings(
      scansPerSend: 3,
      wifiScanTimeMs: 120 * 1000, // WIFI_SCAN_TIME_MS
      bluetoothScanTimeMs: 15 * 1000, // BLUETOOTH_SCAN_TIME_MS
      wifiChannelScanTimeMs: 500, // CHANNEL_SCAN_TIME_MS
      minimalEncounterCount: 1,
      minRssi: -70,
      minRssiBle: -80,
    );
  }

  factory BoardSettings.fromJson(Map<String, dynamic> json) {
    return BoardSettings(
      boardId: json['board_id'] as int?,
      scansPerSend: json['scans_per_send'] as int,
      wifiScanTimeMs: json['wifi_scan_time_ms'] as int,
      bluetoothScanTimeMs: json['bluetooth_scan_time_ms'] as int,
      wifiChannelScanTimeMs: json['wifi_channel_scan_time_ms'] as int,
      minimalEncounterCount: json['minimal_encounter_count'] as int,
      minRssi: json['min_rssi'] as int,
      minRssiBle: json['min_rssi_ble'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scans_per_send': scansPerSend,
      'wifi_scan_time_ms': wifiScanTimeMs,
      'bluetooth_scan_time_ms': bluetoothScanTimeMs,
      'wifi_channel_scan_time_ms': wifiChannelScanTimeMs,
      'minimal_encounter_count': minimalEncounterCount,
      'min_rssi': minRssi,
      'min_rssi_ble': minRssiBle,
    };
  }
}
