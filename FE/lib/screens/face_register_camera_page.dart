import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/face_service.dart';

class FaceRegisterCameraPage extends StatefulWidget {
  final UserModel user;

  const FaceRegisterCameraPage({super.key, required this.user});

  @override
  State<FaceRegisterCameraPage> createState() => _FaceRegisterCameraPageState();
}

class _FaceRegisterCameraPageState extends State<FaceRegisterCameraPage>
    with TickerProviderStateMixin {

  static const int TOTAL_SAMPLES = 20;

  CameraController? _controller;
  bool _loading = true;
  bool _processing = false;

  int _currentSample = 0;
  String _message = "Đưa khuôn mặt vào khung tròn";

  final FaceService _faceService = FaceService();
  late AnimationController _pulseController;

  final List<String> _hints = [
    "Giữ thẳng khuôn mặt",
    "Xoay nhẹ sang trái",
    "Xoay nhẹ sang phải",
    "Nhìn gần camera",
    "Giữ ánh sáng ổn định",
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCam = cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        frontCam,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      setState(() {
        _message = "Không thể mở camera";
        _loading = false;
      });
    }
  }

  // ===================== AUTO REGISTER 20 SAMPLES =====================
  Future<void> _startAutoRegister() async {
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _processing) return;

    setState(() {
      _processing = true;
      _currentSample = 0;
      _message = "Bắt đầu đăng ký (0/$TOTAL_SAMPLES)";
    });

    while (_currentSample < TOTAL_SAMPLES && mounted) {
      try {
        final pic = await _controller!.takePicture();
        final bytes = await pic.readAsBytes();
        final base64Img = base64Encode(bytes);

        final res = await _faceService.registerFace(
          userId: widget.user.userId,
          imageBase64: base64Img,
        );

        if (res != null) {
          _currentSample++;
          setState(() {
            _message =
            "Mẫu $_currentSample / $TOTAL_SAMPLES\n"
                "${_hints[_currentSample % _hints.length]}";
          });
        }

        // Delay để người dùng đổi góc
        await Future.delayed(const Duration(milliseconds: 900));
      } catch (e) {
        debugPrint("Register error: $e");
      }
    }

    if (!mounted) return;

    setState(() {
      _processing = false;
      _message = "Đăng ký thành công!\nĐã lưu $TOTAL_SAMPLES mẫu khuôn mặt";
    });

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Text("Đăng ký khuôn mặt"),
      ),
      body: _loading
          ? const Center(
        child: CircularProgressIndicator(color: Colors.white),
      )
          : Stack(
        children: [
          // ================= Camera Preview =================
          Positioned.fill(child: CameraPreview(_controller!)),

          // ================= Overlay =================
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.4)),
          ),

          // ================= Face Circle =================
          Center(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) {
                return Transform.scale(
                  scale: 1 + (_pulseController.value * 0.05),
                  child: Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _processing
                            ? Colors.orange
                            : Colors.cyanAccent.withOpacity(0.8),
                        width: 4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ================= Instructions =================
          Positioned(
            top: 100,
            left: 20,
            right: 20,
            child: Column(
              children: const [
                Icon(Icons.face_retouching_natural_rounded,
                    size: 50, color: Colors.white),
                SizedBox(height: 12),
                Text(
                  "Đưa khuôn mặt vào giữa khung tròn",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                Text(
                  "Giữ thẳng mặt, ánh sáng tốt",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // ================= Progress =================
          Positioned(
            bottom: 210,
            left: 40,
            right: 40,
            child: LinearProgressIndicator(
              value: _currentSample / TOTAL_SAMPLES,
              color: Colors.cyanAccent,
              backgroundColor: Colors.white24,
            ),
          ),

          // ================= Message =================
          Positioned(
            bottom: 160,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _processing
                    ? Colors.orange.withOpacity(0.85)
                    : Colors.black.withOpacity(0.65),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

          // ================= Capture Button =================
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: InkWell(
                onTap: _processing ? null : _startAutoRegister,
                borderRadius: BorderRadius.circular(60),
                child: Container(
                  width: 85,
                  height: 85,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _processing ? Colors.grey : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.5),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: _processing
                      ? const Padding(
                    padding: EdgeInsets.all(18),
                    child: CircularProgressIndicator(
                      color: Colors.black,
                      strokeWidth: 3,
                    ),
                  )
                      : const Icon(Icons.camera_alt_rounded,
                      size: 38, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
