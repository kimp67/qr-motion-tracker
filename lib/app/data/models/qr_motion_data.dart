class QRMotionData {
  final DateTime timestamp;
  final double x;
  final double y;
  final double velocityX;
  final double velocityY;

  QRMotionData({
    required this.timestamp,
    required this.x,
    required this.y,
    this.velocityX = 0.0,
    this.velocityY = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'x': x,
      'y': y,
      'velocityX': velocityX,
      'velocityY': velocityY,
    };
  }

  factory QRMotionData.fromJson(Map<String, dynamic> json) {
    return QRMotionData(
      timestamp: DateTime.parse(json['timestamp']),
      x: json['x'],
      y: json['y'],
      velocityX: json['velocityX'] ?? 0.0,
      velocityY: json['velocityY'] ?? 0.0,
    );
  }
}
