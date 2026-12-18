import 'package:flutter/material.dart';

import '../../../models/food_model.dart';
import 'widgets/pickup_status_card.dart';
import 'widgets/qr_code_card.dart';
import 'widgets/pickup_schedule_card.dart';
import 'widgets/merchant_location_card.dart';
import 'widgets/order_detail_card.dart';
import 'widgets/pickup_instruction_card.dart';

class PickupQrPage extends StatelessWidget {
  final Map<String, dynamic> order;
  final FoodModel food;
  final int quantity;

  const PickupQrPage({
    super.key,
    required this.order,
    required this.food,
    required this.quantity,
  });

  Map<String, dynamic>? get _mitra {
    final raw = order['mitra'];
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  @override
  Widget build(BuildContext context) {
    final mitra = _mitra;
    final status =
        order['order_status']?.toString() ?? '';
    final pickupTime =
        _parseDate(order['waktu_pengambilan']);
    final createdAt = _parseDate(order['created_at']);

    return Scaffold(
      backgroundColor: const Color(0xffF7F8FA),
      appBar: AppBar(
        title: const Text('Tiket Pengambilan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            PickupStatusCard(status: status),
            const SizedBox(height: 16),
            QrCodeCard(
              pickupCode:
                  order['kode_pengambilan']?.toString() ??
                  '',
            ),
            const SizedBox(height: 16),
            PickupScheduleCard(
              pickupTime: pickupTime,
              createdAt: createdAt,
            ),
            const SizedBox(height: 16),
            MerchantLocationCard(
              storeName: mitra?['nama_toko']?.toString() ??
                  'Toko',
              address: mitra?['alamat']?.toString() ??
                  'Alamat toko belum tersedia.',
              phone:
                  mitra?['nomor_telepon']?.toString() ?? '',
            ),
            const SizedBox(height: 16),
            OrderDetailCard(
              food: food,
              quantity: quantity,
              order: order,
            ),
            const SizedBox(height: 16),
            const PickupInstructionCard(),
          ],
        ),
      ),
    );
  }
}
