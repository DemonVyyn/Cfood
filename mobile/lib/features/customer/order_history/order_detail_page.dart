class MerchantOrderModel {
  final int id;
  final String customerName;
  final String productName;
  final String categoryName;
  final String storeName;
  final String status;
  final String pickupCode;
  final String pickupTime;
  final double totalPrice;
  final String paymentStatus;
  final String paymentMethod;
  final DateTime? createdAt;
  final List<OrderItemModel> items;

  MerchantOrderModel({
    required this.id,
    required this.customerName,
    required this.productName,
    required this.categoryName,
    required this.storeName,
    required this.status,
    required this.pickupCode,
    required this.pickupTime,
    required this.totalPrice,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.createdAt,
    required this.items,
  });

  factory MerchantOrderModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawItems = json['items'];

    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map(
              (item) => OrderItemModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList()
        : <OrderItemModel>[];

    String productName = '';
    String categoryName = '';

    if (parsedItems.isNotEmpty) {
      productName = parsedItems.first.productName;
      categoryName = parsedItems.first.categoryName;
    }

    final payment = json['pembayaran'];
    final paymentMap = payment is Map ? payment : null;

    return MerchantOrderModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      customerName: json['customer'] is Map
          ? json['customer']['nama']?.toString() ?? ''
          : '',
      productName: productName,
      categoryName: categoryName,
      storeName: _extractStoreName(json),
      status: json['order_status']?.toString() ?? '',
      pickupCode: json['kode_pengambilan']?.toString() ?? '',
      pickupTime: json['waktu_pengambilan']?.toString() ?? '',
      totalPrice: _toDouble(json['total_harga']),
      paymentStatus:
          paymentMap?['status_pembayaran']?.toString() ??
              'unknown',
      paymentMethod:
          paymentMap?['metode_pembayaran']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      items: parsedItems,
    );
  }

  static String _extractStoreName(
    Map<String, dynamic> json,
  ) {
    final mitra = json['mitra'];

    if (mitra is Map && mitra['nama_toko'] != null) {
      return mitra['nama_toko'].toString();
    }

    final items = json['items'];

    if (items is List && items.isNotEmpty) {
      final first = items.first;

      if (first is Map) {
        final menu = first['menu'];

        if (menu is Map) {
          final m = menu['mitra'];

          if (m is Map && m['nama_toko'] != null) {
            return m['nama_toko'].toString();
          }
        }
      }
    }

    return '';
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class OrderItemModel {
  final String productName;
  final String categoryName;
  final int quantity;
  final double unitPrice;
  final double subtotal;

  OrderItemModel({
    required this.productName,
    required this.categoryName,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final menu = json['menu'];
    final menuMap = menu is Map ? menu : <dynamic, dynamic>{};

    final quantity = _toInt(
      json['jumlah'] ??
          json['quantity'] ??
          json['qty'] ??
          json['kuantitas'],
    );

    final unitPrice = _toDouble(
      json['harga_satuan'] ??
          json['harga'] ??
          json['unit_price'] ??
          menuMap['harga_diskon'] ??
          menuMap['harga_original'] ??
          menuMap['harga'],
    );

    final subtotal = _toDouble(
      json['subtotal'] ??
          json['sub_total'] ??
          json['total_harga'],
    );

    return OrderItemModel(
      productName: menuMap['nama']?.toString() ??
          json['nama_produk']?.toString() ??
          json['product_name']?.toString() ??
          '',
      categoryName: menuMap['kategori']?.toString() ?? '',
      quantity: quantity,
      unitPrice: unitPrice,
      subtotal: subtotal > 0
          ? subtotal
          : quantity * unitPrice,
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
