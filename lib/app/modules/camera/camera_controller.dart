import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../data/models/qr_motion_data.dart';
import 'dart:async';

class CameraController extends GetxController {
  final MobileScannerController scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  // Observable variables
  final RxList<QRMotionData> motionDataList = <QRMotionData>[].obs;
  final RxBool isTracking = false.obs;
  final RxString qrCodeData = ''.obs;
  final RxDouble currentX = 0.0.obs;
  final RxDouble currentY = 0.0.obs;
  final RxDouble velocityX = 0.0.obs;
  final RxDouble velocityY = 0.0.obs;
  
  // Previous position for velocity calculation
  double? previousX;
  double? previousY;
  DateTime? previousTime;
  
  // Maximum data points to keep
  final int maxDataPoints = 100;

  @override
  void onInit() {
    super.onInit();
    startScanning();
  }

  @override
  void onClose() {
    scannerController.dispose();
    super.onClose();
  }

  void startScanning() {
    isTracking.value = true;
    scannerController.start();
  }

  void stopScanning() {
    isTracking.value = false;
    scannerController.stop();
  }

  void toggleTracking() {
    if (isTracking.value) {
      stopScanning();
    } else {
      startScanning();
    }
  }

  void onQRCodeDetected(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    
    if (barcodes.isEmpty) return;
    
    for (final barcode in barcodes) {
      if (barcode.corners != null && barcode.corners!.isNotEmpty) {
        // Calculate center point of QR code
        double centerX = 0;
        double centerY = 0;
        
        for (var corner in barcode.corners!) {
          centerX += corner.dx;
          centerY += corner.dy;
        }
        
        centerX /= barcode.corners!.length;
        centerY /= barcode.corners!.length;
        
        currentX.value = centerX;
        currentY.value = centerY;
        
        // Calculate velocity
        final now = DateTime.now();
        if (previousX != null && previousY != null && previousTime != null) {
          final timeDiff = now.difference(previousTime!).inMilliseconds / 1000.0;
          if (timeDiff > 0) {
            velocityX.value = (centerX - previousX!) / timeDiff;
            velocityY.value = (centerY - previousY!) / timeDiff;
          }
        }
        
        // Store motion data
        final motionData = QRMotionData(
          timestamp: now,
          x: centerX,
          y: centerY,
          velocityX: velocityX.value,
          velocityY: velocityY.value,
        );
        
        motionDataList.add(motionData);
        
        // Keep only the last maxDataPoints
        if (motionDataList.length > maxDataPoints) {
          motionDataList.removeAt(0);
        }
        
        // Update previous values
        previousX = centerX;
        previousY = centerY;
        previousTime = now;
        
        // Update QR code data
        if (barcode.rawValue != null) {
          qrCodeData.value = barcode.rawValue!;
        }
      }
    }
  }

  void clearData() {
    motionDataList.clear();
    previousX = null;
    previousY = null;
    previousTime = null;
    currentX.value = 0.0;
    currentY.value = 0.0;
    velocityX.value = 0.0;
    velocityY.value = 0.0;
    qrCodeData.value = '';
  }

  void toggleTorch() {
    scannerController.toggleTorch();
  }

  void switchCamera() {
    scannerController.switchCamera();
  }
}
