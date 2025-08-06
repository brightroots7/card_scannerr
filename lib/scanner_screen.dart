import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'card_parser.dart';
import 'models/card_details.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  final textRecognizer = TextRecognizer();
  bool _hasPermission = false;
  String _statusMessage = 'Initializing...';
  CardDetails? _frontDetails;
  File? _frontImage;
  bool _isScanningBack = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() => _statusMessage = 'Camera permission denied');
      return;
    }

    try {
      final cameras = await availableCameras();
      final backCamera = cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(backCamera, ResolutionPreset.medium);
      await _controller!.initialize();

      setState(() {
        _hasPermission = true;
        _statusMessage = '';
      });
    } catch (e) {
      setState(() => _statusMessage = 'Camera error: $e');
    }
  }

  Future<void> _captureAndScan() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final file = await _controller!.takePicture();
      final inputImage = InputImage.fromFilePath(file.path);
      final recognizedText = await textRecognizer.processImage(inputImage);

      if (_isScanningBack) {
        // Processing back of the card (for CVV)
        final cvv = CardParser.extractCVV(recognizedText.text);

        if (_frontDetails != null) {
          final completeCard = CardDetails(
            cardNumber: _frontDetails!.cardNumber,
            expiryDate: _frontDetails!.expiryDate,
            cvv: cvv,
            frontImage: _frontImage,
            backImage: File(file.path),
          );
          Navigator.pop(context, completeCard);
        }
      } else {
        // Processing front of the card
        final cardNumber = CardParser.extractCardNumber(recognizedText.text);
        final expiryDate = CardParser.extractExpiryDate(recognizedText.text);

        if (cardNumber != null && expiryDate != null) {
          setState(() {
            _frontDetails = CardDetails(
              cardNumber: cardNumber,
              expiryDate: expiryDate,
            );
            _frontImage = File(file.path);
            _isScanningBack = true;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Front captured! Now scan the back for CVV'),
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Couldn't detect card info")),
          );
        }
      }
    } catch (e) {
      debugPrint('Capture error: $e');
    }
  }

  void _resetScan() {
    setState(() {
      _frontDetails = null;
      _frontImage = null;
      _isScanningBack = false;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isScanningBack ? 'Scan Back (CVV)' : 'Scan Front'),
        leading: _isScanningBack
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _resetScan,
        )
            : null,
      ),
      body: Stack(
        children: [
          _buildCameraPreview(),
          if (_isScanningBack)
            Positioned(
              top: 20,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                color: Colors.black54,
                child: const Text(
                  'Scan the back of the card to capture CVV',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'capture',
        onPressed: _captureAndScan,
        child: const Icon(Icons.camera_alt),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildCameraPreview() {
    if (_hasPermission && _controller != null && _controller!.value.isInitialized) {
      return CameraPreview(_controller!);
    } else {
      return Center(child: Text(_statusMessage));
    }
  }
}