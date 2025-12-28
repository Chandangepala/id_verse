import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/user_model.dart';

class PrintService {
  Future<void> printIdCard(UserModel user, Uint8List? profileImageBytes, Uint8List? qrCodeBytes) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Container(
              width: 350,
              height: 200,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Row(
                children: [
                  // Profile Image
                  if (profileImageBytes != null)
                    pw.Container(
                      width: 100,
                      height: 100,
                      margin: const pw.EdgeInsets.all(10),
                      child: pw.Image(pw.MemoryImage(profileImageBytes)),
                    ),
                  
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.center,
                      children: [
                        pw.Text('${user.firstName} ${user.lastName}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                        pw.Text('ID: ${user.id}'),
                        pw.Text('Role: ${user.organization ?? "Employee"}'),
                        pw.SizedBox(height: 10),
                        pw.Text('Mobile: ${user.mobileNumber}'),
                        pw.Text('Email: ${user.email}'),
                      ],
                    ),
                  ),

                  // QR Code
                  if (qrCodeBytes != null)
                    pw.Container(
                      width: 80,
                      height: 80,
                      margin: const pw.EdgeInsets.all(10),
                      child: pw.Image(pw.MemoryImage(qrCodeBytes)),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }
}
