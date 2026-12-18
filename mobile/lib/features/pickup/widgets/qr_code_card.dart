import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:gal/gal.dart';

class QrCodeCard extends StatefulWidget {
  final String pickupCode;

  const QrCodeCard({
    super.key,
    required this.pickupCode,
  });

  @override
  State<QrCodeCard> createState() => _QrCodeCardState();
}

class _QrCodeCardState extends State<QrCodeCard> {
  bool _isDownloading = false;

  Future<void> _downloadQrCode() async {
    final code = widget.pickupCode.trim();

    if (code.isEmpty) {
      return;
    }

    setState(() {
      _isDownloading = true;
    });

    try {
      // Membuat QR Code menjadi gambar PNG.
      final painter = QrPainter(
        data: code,
        version: QrVersions.auto,
        gapless: true,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
      );

      final imageData = await painter.toImageData(
        1024,
        format: ui.ImageByteFormat.png,
      );

      if (imageData == null) {
        throw Exception('Gagal membuat gambar QR Code.');
      }

      final bytes = imageData.buffer.asUint8List();

      // Menyimpan QR Code ke Gallery Android.
      await Gal.putImageBytes(
        bytes,
        name: 'CheaFood_QR_${DateTime.now().millisecondsSinceEpoch}',
        album: 'CheaFood',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('QR Code berhasil disimpan ke Galeri!'),
          backgroundColor: Colors.green,
        ),
      );
    } on GalException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan QR Code: ${e.type.message}'),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasCode = widget.pickupCode.trim().isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Voucher Pengambilan Surplus',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: 220,
              height: 220,
              alignment: Alignment.center,
              color: Colors.white,
              child: hasCode
                  ? QrImageView(
                      data: widget.pickupCode.trim(),
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                      errorCorrectionLevel: QrErrorCorrectLevel.M,
                    )
                  : const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
            ),

            const SizedBox(height: 16),

            SelectableText(
              hasCode
                  ? widget.pickupCode
                  : 'Kode pengambilan tidak tersedia',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tunjukkan QR ini kepada Mitra saat mengambil pesanan.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // Tombol Download QR Code.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: hasCode && !_isDownloading
                    ? _downloadQrCode
                    : null,
                icon: _isDownloading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download),
                label: Text(
                  _isDownloading
                      ? 'Menyimpan QR Code...'
                      : 'Download QR Code',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Tombol Kembali ke Beranda.
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.home),
                label: const Text('Kembali ke Beranda'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
