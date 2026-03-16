import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/user_model.dart';
import '../services/api_config.dart';

class AttendanceCameraPage extends StatefulWidget {
  final UserModel user;
  final int classId;
  final int sessionId;

  const AttendanceCameraPage({
    super.key,
    required this.user,
    required this.classId,
    required this.sessionId,
  });

  @override
  State<AttendanceCameraPage> createState() => _AttendanceCameraPageState();
}

class _AttendanceCameraPageState extends State<AttendanceCameraPage> {
  CameraController? _controller;
  bool _isProcessing = false;
  String _message = "Đưa khuôn mặt vào khung để điểm danh";

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _controller!.initialize();

    if (mounted) {
      setState(() {});
      _startFaceRecognitionLoop();
    }
  }

  void _startFaceRecognitionLoop() async {
    while (mounted && _controller?.value.isInitialized == true) {
      if (_isProcessing) {
        await Future.delayed(const Duration(milliseconds: 500));
        continue;
      }

      _isProcessing = true;
      setState(() => _message = "Đang nhận diện...");

      try {
        final image = await _controller!.takePicture();
        final bytes = await image.readAsBytes();
        final base64Image = base64Encode(bytes);

        final response = await http.post(
          Uri.parse("${ApiConfig.baseUrl}/face/recognize"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "image_base64": base64Image,
            "class_id": widget.classId,
            "session_id": widget.sessionId,
          }),
        );

        if (!mounted) return;

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          // 1. Không nhận diện được
          if (data["status"] != "success") {
            setState(() => _message = "Không nhận diện được khuôn mặt");
            _isProcessing = false;
            await Future.delayed(const Duration(seconds: 1));
            continue;
          }

          final recognizedUserId = data["user_id"]?.toString() ?? "";

          // 2. Sai người
          if (recognizedUserId != widget.user.userId) {
            setState(() => _message = "Khuôn mặt không khớp!");
            await Future.delayed(const Duration(seconds: 2));
            _isProcessing = false;
            continue;
          }

          // 3. Gọi API check-in
          final checkinRes = await http.post(
            Uri.parse(
              "${ApiConfig.baseUrl}/attendance/checkin/${widget.classId}/${widget.sessionId}/$recognizedUserId",
            ),
          );

          if (checkinRes.statusCode == 200) {
            final checkinData = jsonDecode(checkinRes.body);

            // Đã điểm danh
            if (checkinData["already"] == true) {
              setState(() => _message =
              "Bạn đã điểm danh trước đó\n ${checkinData["time"]}");
              await Future.delayed(const Duration(seconds: 2));
              if (mounted) Navigator.pop(context);
              return;
            }

            // Điểm danh thành công
            setState(() => _message =
            " Điểm danh thành công\n ${checkinData["time"]}");
            await Future.delayed(const Duration(seconds: 2));

            if (mounted) Navigator.pop(context);
            return;
          } else {
            setState(() => _message = "Lưu điểm danh thất bại");
          }
        } else {
          setState(() => _message = "Lỗi server (${response.statusCode})");
        }
      } catch (e) {
        setState(() => _message = "Lỗi kết nối");
      }

      _isProcessing = false;
      await Future.delayed(const Duration(milliseconds: 800));
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  IconData _statusIcon() {
    if (_message.contains("thành công")) return Icons.check_circle;
    if (_message.contains("không khớp")) return Icons.error;
    if (_message.contains("Không nhận diện")) return Icons.face_retouching_off;
    return Icons.face;
  }

  Color _statusColor() {
    if (_message.contains("thành công")) return Colors.greenAccent;
    if (_message.contains("không khớp")) return Colors.redAccent;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Camera preview
          SizedBox.expand(child: CameraPreview(_controller!)),

          // Gradient overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black54,
                  Colors.transparent,
                  Colors.black87,
                ],
              ),
            ),
          ),

          // Khung nhận diện (oval)
          Center(
            child: Container(
              width: 280,
              height: 360,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(180),
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.15),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
            ),
          ),

          // Header
          Positioned(
            top: 50,
            left: 16,
            right: 16,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    "Điểm danh khuôn mặt",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          // Status card
          Positioned(
            bottom: 110,
            left: 24,
            right: 24,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.75),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white24),
              ),
              child: Column(
                children: [
                  Icon(
                    _statusIcon(),
                    color: _statusColor(),
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hint
          const Positioned(
            bottom: 60,
            left: 24,
            right: 24,
            child: Text(
              "Giữ khuôn mặt thẳng và đủ ánh sáng",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
