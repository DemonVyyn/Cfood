import 'package:flutter/material.dart';

class PickupScheduleCard extends StatelessWidget {
  final DateTime? pickupTime;
  final DateTime? createdAt;

  const PickupScheduleCard({
    super.key,
    this.pickupTime,
    this.createdAt,
  });

  String _format(DateTime value) {
    final local = value.toLocal();
    final hour =
        local.hour.toString().padLeft(2, '0');
    final minute =
        local.minute.toString().padLeft(2, '0');

    return '${local.day}/${local.month}/${local.year} '
        'pukul $hour:$minute WIB';
  }

  String get _subtitle {
    if (pickupTime != null) {
      return 'Diambil pada ${_format(pickupTime!)}';
    }

    if (createdAt != null) {
      return 'Menunggu konfirmasi mitra · dibuat '
          '${_format(createdAt!)}';
    }

    return 'Menunggu konfirmasi mitra';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: const Icon(
            Icons.access_time,
            color: Colors.green,
          ),
        ),
        title: const Text('Jadwal Pengambilan'),
        subtitle: Text(_subtitle),
      ),
    );
  }
}
