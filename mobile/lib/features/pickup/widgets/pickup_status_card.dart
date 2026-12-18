import 'package:flutter/material.dart';

class PickupStatusCard extends StatelessWidget {
  final String status;

  const PickupStatusCard({
    super.key,
    required this.status,
  });

  String get _label {
    switch (status) {
      case 'menunggu_pembayaran':
      case 'menunggu':
        return 'Menunggu Pembayaran';
      case 'dibayar':
        return 'Pembayaran Diterima';
      case 'diproses':
        return 'Pesanan Diproses';
      case 'siap_diambil':
        return 'Siap Diambil di Outlet';
      case 'selesai':
        return 'Sudah Diambil';
      case 'dibatalkan':
        return 'Pesanan Dibatalkan';
      default:
        return status.isEmpty
            ? 'Status tidak diketahui'
            : status.replaceAll('_', ' ');
    }
  }

  Color get _color {
    switch (status) {
      case 'menunggu_pembayaran':
      case 'menunggu':
        return Colors.orange;
      case 'dibatalkan':
        return Colors.red;
      case 'selesai':
        return Colors.teal;
      case 'siap_diambil':
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _color,
            child: const Icon(
              Icons.store,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'STATUS PESANAN',
                  style: TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 4),
                Text(
                  _label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
