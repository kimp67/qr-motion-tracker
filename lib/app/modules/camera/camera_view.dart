import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:fl_chart/fl_chart.dart';
import 'camera_controller.dart' as cam;

class CameraView extends GetView<cam.CameraController> {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'QR 움직임 추적',
          style: TextStyle(fontSize: 16.sp),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: controller.toggleTorch,
            tooltip: '플래시',
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_android),
            onPressed: controller.switchCamera,
            tooltip: '카메라 전환',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: controller.clearData,
            tooltip: '데이터 초기화',
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera Preview
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                MobileScanner(
                  controller: controller.scannerController,
                  onDetect: controller.onQRCodeDetected,
                ),
                // Overlay with QR code info
                Positioned(
                  top: 2.h,
                  left: 2.w,
                  right: 2.w,
                  child: Obx(() => _buildInfoOverlay()),
                ),
              ],
            ),
          ),
          
          // Graph Section
          Expanded(
            flex: 4,
            child: Container(
              color: Colors.grey[100],
              child: Column(
                children: [
                  // Stats Row
                  Obx(() => _buildStatsRow()),
                  
                  // Graphs
                  Expanded(
                    child: Obx(() => _buildGraphs()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Obx(
        () => FloatingActionButton.extended(
          onPressed: controller.toggleTracking,
          icon: Icon(
            controller.isTracking.value ? Icons.pause : Icons.play_arrow,
          ),
          label: Text(
            controller.isTracking.value ? '일시정지' : '시작',
            style: TextStyle(fontSize: 12.sp),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoOverlay() {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(2.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QR 데이터: ${controller.qrCodeData.value.isEmpty ? "감지 중..." : controller.qrCodeData.value}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            '위치: X=${controller.currentX.value.toStringAsFixed(1)}, Y=${controller.currentY.value.toStringAsFixed(1)}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10.sp,
            ),
          ),
          Text(
            '데이터 포인트: ${controller.motionDataList.length}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'X 위치',
            controller.currentX.value.toStringAsFixed(1),
            Colors.blue,
          ),
          _buildStatItem(
            'Y 위치',
            controller.currentY.value.toStringAsFixed(1),
            Colors.red,
          ),
          _buildStatItem(
            'X 속도',
            controller.velocityX.value.toStringAsFixed(1),
            Colors.green,
          ),
          _buildStatItem(
            'Y 속도',
            controller.velocityY.value.toStringAsFixed(1),
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.sp,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildGraphs() {
    if (controller.motionDataList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_2, size: 15.w, color: Colors.grey),
            SizedBox(height: 2.h),
            Text(
              'QR 코드를 스캔하세요',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Position Graph (X, Y)
          Container(
            height: 25.h,
            padding: EdgeInsets.all(3.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '위치 그래프',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 1.h),
                Expanded(child: _buildPositionChart()),
              ],
            ),
          ),
          
          Divider(height: 1, thickness: 1),
          
          // Velocity Graph
          Container(
            height: 25.h,
            padding: EdgeInsets.all(3.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '속도 그래프',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 1.h),
                Expanded(child: _buildVelocityChart()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPositionChart() {
    final xSpots = <FlSpot>[];
    final ySpots = <FlSpot>[];
    
    for (int i = 0; i < controller.motionDataList.length; i++) {
      final data = controller.motionDataList[i];
      xSpots.add(FlSpot(i.toDouble(), data.x));
      ySpots.add(FlSpot(i.toDouble(), data.y));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: TextStyle(fontSize: 8.sp),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: xSpots,
            isCurved: true,
            color: Colors.blue,
            barWidth: 2,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
          LineChartBarData(
            spots: ySpots,
            isCurved: true,
            color: Colors.red,
            barWidth: 2,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
        ],
        lineTouchData: LineTouchData(enabled: false),
      ),
    );
  }

  Widget _buildVelocityChart() {
    final vxSpots = <FlSpot>[];
    final vySpots = <FlSpot>[];
    
    for (int i = 0; i < controller.motionDataList.length; i++) {
      final data = controller.motionDataList[i];
      vxSpots.add(FlSpot(i.toDouble(), data.velocityX));
      vySpots.add(FlSpot(i.toDouble(), data.velocityY));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: TextStyle(fontSize: 8.sp),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: vxSpots,
            isCurved: true,
            color: Colors.green,
            barWidth: 2,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
          LineChartBarData(
            spots: vySpots,
            isCurved: true,
            color: Colors.orange,
            barWidth: 2,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(show: false),
          ),
        ],
        lineTouchData: LineTouchData(enabled: false),
      ),
    );
  }
}
