import 'dart:typed_data';
import 'package:camera/camera.dart';

class CameraService {
  CameraController? controller;

  Future<void> initCamera() async {
    final cameras = await availableCameras();
    final frontCamera =
    cameras.firstWhere((cam) => cam.lensDirection == CameraLensDirection.front);

    controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller!.initialize();
  }

  Future<Uint8List> takePictureBytes() async {
    final XFile file = await controller!.takePicture();
    return await file.readAsBytes();
  }

  void dispose() {
    controller?.dispose();
  }
}
