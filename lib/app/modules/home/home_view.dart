import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'QR Motion Tracker',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 2,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // App Icon
              Icon(
                Icons.qr_code_scanner,
                size: 30.w,
                color: Colors.deepPurple,
              ),
              SizedBox(height: 4.h),
              
              // Title
              Text(
                'QR 코드 움직임 추적',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2.h),
              
              // Description
              Text(
                '카메라를 고정하고 QR 코드를 움직여보세요.\n실시간으로 움직임을 그래프로 확인할 수 있습니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              SizedBox(height: 6.h),
              
              // Start Button
              ElevatedButton.icon(
                onPressed: controller.startTracking,
                icon: Icon(Icons.camera_alt, size: 6.w),
                label: Text(
                  '추적 시작',
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3.w),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              
              // Info Cards
              _buildInfoCard(
                icon: Icons.videocam,
                title: '실시간 카메라',
                description: 'QR 코드를 실시간으로 감지합니다',
              ),
              SizedBox(height: 2.h),
              _buildInfoCard(
                icon: Icons.show_chart,
                title: '움직임 그래프',
                description: 'X, Y 축 움직임을 그래프로 표시합니다',
              ),
              SizedBox(height: 2.h),
              _buildInfoCard(
                icon: Icons.speed,
                title: '속도 분석',
                description: '실시간 속도와 방향을 분석합니다',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 8.w, color: Colors.deepPurple),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
