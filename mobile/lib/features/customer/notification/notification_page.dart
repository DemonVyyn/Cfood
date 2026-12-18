import 'package:flutter/material.dart';

import '../../../core/storage/storage_service.dart';
import '../../../models/notification_model.dart';
import '../../../services/notification_service.dart';
import 'widgets/notification_card.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() =>
      _NotificationPageState();
}

class _NotificationPageState
    extends State<NotificationPage> {
  final NotificationService _notificationService =
      NotificationService();

  List<NotificationModel> _notifications = [];
  final Set<int> _readIds = {};

  bool _loading = false;
  bool _isMarkingAll = false;
  bool _onlyUnread = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<String> _getToken() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Sesi login berakhir. Silakan login kembali.',
      );
    }

    return token;
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    try {
      final token = await _getToken();

      final result = await _notificationService
          .getCustomerNotifications(token);

      if (!mounted) return;

      result.sort(
        (a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(
              a.createdAt ?? DateTime(2000),
            ),
      );

      setState(() {
        _notifications = result;
        _readIds.clear();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat notifikasi: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  bool _isUnread(NotificationModel notification) {
    if (_readIds.contains(notification.id)) {
      return false;
    }

    return !notification.isRead;
  }

  int get _unreadCount =>
      _notifications.where(_isUnread).length;

  List<NotificationModel> get _visibleNotifications =>
      _notifications.where((notification) {
        if (!_onlyUnread) return true;
        return _isUnread(notification);
      }).toList();

  Future<void> _markAsRead(int id) async {
    final notification = _notifications
        .where((item) => item.id == id);

    if (notification.isEmpty) return;
    if (!_isUnread(notification.first)) return;

    try {
      final token = await _getToken();

      await _notificationService.markCustomerAsRead(
        token: token,
        notificationId: id,
      );

      if (!mounted) return;

      setState(() {
        _readIds.add(id);
        if (_onlyUnread && _unreadCount == 0) {
          _onlyUnread = false;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menandai notifikasi: $e',
          ),
        ),
      );
    }
  }

  Future<void> _markAllRead() async {
    if (_unreadCount == 0) return;

    setState(() => _isMarkingAll = true);

    try {
      final token = await _getToken();

      await _notificationService
          .markAllCustomerAsRead(token);

      if (!mounted) return;

      setState(() {
        _readIds.addAll(
          _notifications.map((n) => n.id),
        );
        _onlyUnread = false;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menandai notifikasi: $e',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isMarkingAll = false);
      }
    }
  }

  IconData _iconFor(NotificationModel notification) {
    final text =
        '${notification.title} ${notification.message}'
            .toLowerCase();

    if (text.contains('dibatalkan')) {
      return Icons.cancel_outlined;
    }
    if (text.contains('siap') ||
        text.contains('diambil')) {
      return Icons.check_circle_outline;
    }
    if (text.contains('pembayaran') ||
        text.contains('refund')) {
      return Icons.payments_outlined;
    }
    if (text.contains('pesanan') ||
        text.contains('baru')) {
      return Icons.receipt_long_outlined;
    }

    return Icons.notifications_outlined;
  }

  Color _colorFor(NotificationModel notification) {
    final text =
        '${notification.title} ${notification.message}'
            .toLowerCase();

    if (text.contains('dibatalkan')) {
      return Colors.red;
    }
    if (text.contains('siap') ||
        text.contains('diambil')) {
      return Colors.green;
    }
    if (text.contains('pembayaran') ||
        text.contains('refund')) {
      return Colors.orange;
    }

    return Colors.blueGrey;
  }

  String _relativeTime(DateTime? dt) {
    if (dt == null) return '';

    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours} jam lalu';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} hari lalu';
    }

    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String _fullDateTime(DateTime? dt) {
    if (dt == null) return '-';

    final local = dt.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  void _showDetail(NotificationModel notification) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _iconFor(notification),
                  color: _colorFor(notification),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    notification.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(notification.message),
            const SizedBox(height: 16),
            _detailRow(
              'Waktu',
              _fullDateTime(notification.createdAt),
            ),
            _detailRow(
              'Status',
              _isUnread(notification)
                  ? 'Belum dibaca'
                  : 'Sudah dibaca',
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Text(
          _unreadCount > 0
              ? '$_unreadCount notifikasi belum dibaca'
              : 'Semua notifikasi sudah dibaca',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
          ),
        ),
        const Spacer(),
        FilterChip(
          label: const Text('Belum dibaca'),
          selected: _onlyUnread,
          onSelected: _unreadCount == 0
              ? null
              : (value) => setState(
                  () => _onlyUnread = value,
                ),
          selectedColor: Colors.green.shade100,
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics:
          const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 96),
        Icon(
          Icons.notifications_none,
          size: 56,
          color: Colors.grey.shade400,
        ),
        const SizedBox(height: 12),
        Text(
          _onlyUnread
              ? 'Tidak ada notifikasi belum dibaca.'
              : 'Belum ada notifikasi.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 8),
        if (_onlyUnread)
          Center(
            child: TextButton.icon(
              onPressed: () => setState(
                () => _onlyUnread = false,
              ),
              icon: const Icon(Icons.list),
              label: const Text(
                'Tampilkan semua notifikasi',
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleNotifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _isMarkingAll
                  ? null
                  : _markAllRead,
              child: Text(
                _isMarkingAll
                    ? 'Memproses...'
                    : 'Tandai dibaca',
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading && _notifications.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : visible.isEmpty
                ? _buildEmptyState()
                : ListView(
                    padding:
                        const EdgeInsets.all(16),
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 8),
                      ...visible.map(
                        (notification) =>
                            NotificationCard(
                          title: notification.title,
                          message: notification.message,
                          time: _relativeTime(
                            notification.createdAt,
                          ),
                          icon: _iconFor(notification),
                          iconColor:
                              _colorFor(notification),
                          isUnread: _isUnread(
                            notification,
                          ),
                          onTap: () {
                            _markAsRead(
                              notification.id,
                            );
                            _showDetail(
                              notification,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
