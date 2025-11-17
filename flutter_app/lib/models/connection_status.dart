enum ConnectionStatus {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error;

  String get displayName {
    switch (this) {
      case ConnectionStatus.disconnected:
        return 'Disconnected';
      case ConnectionStatus.connecting:
        return 'Connecting...';
      case ConnectionStatus.connected:
        return 'Connected';
      case ConnectionStatus.disconnecting:
        return 'Disconnecting...';
      case ConnectionStatus.error:
        return 'Error';
    }
  }

  bool get isConnected => this == ConnectionStatus.connected;
  bool get isConnecting => this == ConnectionStatus.connecting;
  bool get isDisconnected => this == ConnectionStatus.disconnected;
  bool get canConnect => this == ConnectionStatus.disconnected || this == ConnectionStatus.error;
  bool get canDisconnect => this == ConnectionStatus.connected || this == ConnectionStatus.connecting;
}

class ConnectionStats {
  final int uploadSpeed; // bytes per second
  final int downloadSpeed; // bytes per second
  final int totalUpload; // total bytes
  final int totalDownload; // total bytes
  final Duration connectionDuration;

  ConnectionStats({
    this.uploadSpeed = 0,
    this.downloadSpeed = 0,
    this.totalUpload = 0,
    this.totalDownload = 0,
    this.connectionDuration = Duration.zero,
  });

  String get formattedUploadSpeed => _formatBytes(uploadSpeed);
  String get formattedDownloadSpeed => _formatBytes(downloadSpeed);
  String get formattedTotalUpload => _formatBytes(totalUpload);
  String get formattedTotalDownload => _formatBytes(totalDownload);

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B/s';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB/s';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB/s';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB/s';
  }

  String get formattedDuration {
    final hours = connectionDuration.inHours;
    final minutes = connectionDuration.inMinutes.remainder(60);
    final seconds = connectionDuration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
