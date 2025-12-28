import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../providers/user_provider.dart';
import '../services/print_service.dart';
import '../widgets/id_card_widget.dart';

class IdCardScreen extends StatefulWidget {
  const IdCardScreen({super.key});

  @override
  State<IdCardScreen> createState() => _IdCardScreenState();
}

class _IdCardScreenState extends State<IdCardScreen> {
  final GlobalKey _globalKey = GlobalKey();
  final PrintService _printService = PrintService();

  Future<void> _saveImage() async {
    try {
      // Request permissions
      if (Platform.isAndroid) {
        // Gal handles permissions internally mostly, but explicit check is good
        var status = await Permission.storage.status;
        if (!status.isGranted) {
           await Permission.storage.request();
        }
        // For Android 13+ photos permission might be needed, Gal handles this well usually
      }

      RenderRepaintBoundary boundary =
          _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData != null) {
        final Uint8List bytes = byteData.buffer.asUint8List();
        await Gal.putImageBytes(bytes, name: "SmartID_${DateTime.now().millisecondsSinceEpoch}");
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to Gallery')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _printCard() async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    if (user == null) return;

    try {
      // Generate QR Code Image Bytes
      final qrValidationResult = QrValidator.validate(
        data: user.toQrJson(),
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      );
      
      Uint8List? qrBytes;
      if (qrValidationResult.status == QrValidationStatus.valid) {
        final qrPainter = QrPainter.withQr(
          qr: qrValidationResult.qrCode!,
          eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Color(0xFF000000)),
          dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Color(0xFF000000)),
          gapless: true,
        );
        final picData = await qrPainter.toImageData(200);
        qrBytes = picData?.buffer.asUint8List();
      }

      Uint8List? profileBytes;
      if (user.profileImagePath != null) {
        profileBytes = await File(user.profileImagePath!).readAsBytes();
      }

      await _printService.printIdCard(user, profileBytes, qrBytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Print Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    if (user == null) {
      return const Scaffold(body: Center(child: Text('No User Data')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Your ID Card')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IdCardWidget(user: user, globalKey: _globalKey),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _saveImage,
                  icon: const Icon(Icons.download),
                  label: const Text('Save'),
                ),
                ElevatedButton.icon(
                  onPressed: _printCard,
                  icon: const Icon(Icons.print),
                  label: const Text('Print'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
