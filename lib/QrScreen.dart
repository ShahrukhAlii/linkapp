import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ShareVlagScreen extends StatelessWidget {
  const ShareVlagScreen({super.key});

  final String profileLink = "https://vlagit.com/tcYJd";

  Future<void> _downloadQR(BuildContext context) async {
    try {
      final qrPainter = QrPainter(
        data: profileLink,
        version: QrVersions.auto,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
      );

      final image = await qrPainter.toImage(800);
      final byteData =
      await image.toByteData(format: ui.ImageByteFormat.png);

      final bytes = byteData!.buffer.asUint8List();
      final dir = await getApplicationDocumentsDirectory();
      final file =
      File('${dir.path}/vlag_qr.png')..writeAsBytesSync(bytes);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("QR Code downloaded")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to download QR")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text("Share your Vlag profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: profileLink));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Link copied")),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            const Text(
              "Your profile link:",
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                profileLink.replaceFirst("https://", ""),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.copy, color: Color(0xFF61BF7C)),
                  label: const Text(
                    "Copy",
                    style: TextStyle(color: Color(0xFF61BF7C)),
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: profileLink));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Copied")),
                    );
                  },
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  icon: const Icon(Icons.open_in_new, color: Color(0xFF61BF7C)),
                  label: const Text(
                    "Open",
                    style: TextStyle(color: Color(0xFF61BF7C)),
                  ),
                  onPressed: () async {
                    final uri = Uri.parse(profileLink);
                    await launchUrl(uri,
                        mode: LaunchMode.externalApplication);
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                  ),
                ],
              ),
              child: QrImageView(
                data: profileLink,
                size: 220,
                embeddedImageStyle:
                const QrEmbeddedImageStyle(size: Size(40, 40)),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: 280,  // match the QR code width
              height: 60,  // button height smaller for neatness
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF61BF7C),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                icon: const Icon(Icons.download),
                label: const Text("Download QR Code"),
                onPressed: () => _downloadQR(context),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
