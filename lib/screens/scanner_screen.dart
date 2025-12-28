import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../providers/user_provider.dart';
import 'id_card_screen.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool _isScanned = false;
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: [BarcodeFormat.qrCode],
    returnImage: false,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleScan(BarcodeCapture capture) {
    if (_isScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      if (barcode.rawValue != null) {
        try {
          final Map<String, dynamic> data = json.decode(barcode.rawValue!);
          // Validate it has required fields to be a user model
          if (!data.containsKey('id') || !data.containsKey('firstName')) {
             throw Exception("Invalid Data Format");
          }
          
          final user = UserModel.fromMap(data);
          
          setState(() {
            _isScanned = true;
          });

          Provider.of<UserProvider>(context, listen: false).setUser(user);

          // Stop camera before navigating
          _controller.stop();

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const IdCardScreen()),
          );
          return;
        } catch (e) {
          // Only show snackbar if we haven't scanned successfully yet
          if (!_isScanned) {
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(
                 content: Text('Invalid ID Card QR Code'),
                 duration: Duration(milliseconds: 500),
               ),
             );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan ID Card')),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleScan,
            errorBuilder: (context, error, child) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 50),
                    const SizedBox(height: 10),
                    Text(
                      'Camera Error: ${error.errorCode}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              );
            },
          ),
          // Overlay
          Container(
            decoration: ShapeDecoration(
              shape: QrScannerOverlayShape(
                borderColor: Theme.of(context).primaryColor,
                borderRadius: 10,
                borderLength: 30,
                borderWidth: 10,
                cutOutSize: 300,
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Align QR code within the frame',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutSize;
  final double cutOutBottomOffset;

  const QrScannerOverlayShape({
    this.borderColor = Colors.red,
    this.borderWidth = 10.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutSize = 250,
    this.cutOutBottomOffset = 0,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addPath(getOuterPath(rect), Offset.zero)
      ..addRect(_getCutOutRect(rect));
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  Rect _getCutOutRect(Rect rect) {
    return Rect.fromCenter(
      center: rect.center.translate(0, -cutOutBottomOffset),
      width: cutOutSize,
      height: cutOutSize,
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final borderOffset = borderWidth / 2;
    final cutOutRect = _getCutOutRect(rect);

    final backgroundPaint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(rect),
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              cutOutRect,
              Radius.circular(borderRadius),
            ),
          ),
      ),
      backgroundPaint,
    );

    final borderRect = cutOutRect.inflate(borderOffset);

    canvas
      ..drawPath(
        Path()
          ..moveTo(borderRect.left, borderRect.top + borderLength)
          ..lineTo(borderRect.left, borderRect.top + borderRadius)
          ..quadraticBezierTo(
            borderRect.left,
            borderRect.top,
            borderRect.left + borderRadius,
            borderRect.top,
          )
          ..lineTo(borderRect.left + borderLength, borderRect.top)
          ..moveTo(borderRect.right, borderRect.top + borderLength)
          ..lineTo(borderRect.right, borderRect.top + borderRadius)
          ..quadraticBezierTo(
            borderRect.right,
            borderRect.top,
            borderRect.right - borderRadius,
            borderRect.top,
          )
          ..lineTo(borderRect.right - borderLength, borderRect.top)
          ..moveTo(borderRect.right, borderRect.bottom - borderLength)
          ..lineTo(borderRect.right, borderRect.bottom - borderRadius)
          ..quadraticBezierTo(
            borderRect.right,
            borderRect.bottom,
            borderRect.right - borderRadius,
            borderRect.bottom,
          )
          ..lineTo(borderRect.right - borderLength, borderRect.bottom)
          ..moveTo(borderRect.left, borderRect.bottom - borderLength)
          ..lineTo(borderRect.left, borderRect.bottom - borderRadius)
          ..quadraticBezierTo(
            borderRect.left,
            borderRect.bottom,
            borderRect.left + borderRadius,
            borderRect.bottom,
          )
          ..lineTo(borderRect.left + borderLength, borderRect.bottom),
        borderPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          cutOutRect,
          Radius.circular(borderRadius),
        ),
        borderPaint,
      );
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderWidth: borderWidth,
      overlayColor: overlayColor,
    );
  }
}
