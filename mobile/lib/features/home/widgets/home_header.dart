import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/storage_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_photo_provider.dart';
import '../../../services/notification_service.dart';

class HomeHeader extends StatefulWidget {
  final String userName;
  final int totalFoods;
  final VoidCallback? onProfileTap;

  const HomeHeader({
    super.key,
    required this.userName,
    required this.totalFoods,
    this.onProfileTap,
  });

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  String _userLocation = 'Mengambil lokasi...';
  bool _isLoadingLocation = true;
  bool _hasUnreadNotification = false;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
    _checkNotifications();
  }

  void _openProfile(BuildContext context) {
    final callback = widget.onProfileTap;
    if (callback != null) {
      callback();
      return;
    }

    Navigator.pushNamed(context, '/profile');
  }

  Future<void> _checkNotifications() async {
    final token = await StorageService.getToken();

    if (token == null || token.isEmpty || !mounted) return;

    try {
      final notifications = await NotificationService()
          .getCustomerNotifications(token);

      if (!mounted) return;

      setState(() {
        _hasUnreadNotification = notifications
            .any((notification) => !notification.isRead);
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => _hasUnreadNotification = false);
    }
  }

  Future<void> _openNotifications(BuildContext context) async {
    await Navigator.pushNamed(context, '/notification');
    await _checkNotifications();
  }

  // Mengambil lokasi asli perangkat.
  Future<void> _getUserLocation() async {
    if (!mounted) return;

    setState(() {
      _isLoadingLocation = true;
      _userLocation = 'Mengambil lokasi...';
    });

    try {
      // Memeriksa apakah GPS aktif.
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('GPS perangkat tidak aktif.');
      }

      // Memeriksa izin lokasi.
      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. '
          'Aktifkan melalui pengaturan aplikasi.',
        );
      }

      // Mengambil koordinat perangkat.
      final Position position =
          await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      // Mengubah koordinat menjadi alamat.
      final List<Placemark> placemarks =
          await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        throw Exception('Alamat lokasi tidak ditemukan.');
      }

      final Placemark place = placemarks.first;

      // Menentukan nama wilayah.
      final locationParts = [
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
      ];

      final uniqueLocations = <String>[];

      for (final part in locationParts) {
        final value = part?.trim() ?? '';

        if (value.isNotEmpty &&
            !uniqueLocations.contains(value)) {
          uniqueLocations.add(value);
        }
      }

      final location = uniqueLocations.isNotEmpty
          ? uniqueLocations.take(2).join(', ')
          : 'Lokasi tidak diketahui';

      if (!mounted) return;

      setState(() {
        _userLocation = location;
        _isLoadingLocation = false;
      });

      debugPrint('Latitude: ${position.latitude}');
      debugPrint('Longitude: ${position.longitude}');
      debugPrint('Lokasi pengguna: $location');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _userLocation = 'Lokasi tidak tersedia';
        _isLoadingLocation = false;
      });

      debugPrint('Gagal mengambil lokasi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.watch<ProfilePhotoProvider>().photo;
    final photoUrl =
        context.watch<AuthProvider>().user?.fotoProfilUrl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        10,
        20,
        0,
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Color(0xff166534),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lokasi Pengambilan',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _userLocation,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(width: 4),

                        if (_isLoadingLocation)
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xff166534),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Perbarui lokasi',
                onPressed: _isLoadingLocation
                    ? null
                    : _getUserLocation,
                icon: const Icon(
                  Icons.my_location,
                  color: Color(0xff166534),
                ),
              ),

              IconButton(
                tooltip: 'Notifikasi',
                onPressed: () => _openNotifications(context),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(
                      Icons.notifications,
                    ),
                    if (_hasUnreadNotification)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${widget.userName}! 🌿',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        height: 28 / 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      widget.totalFoods > 0
                          ? 'Ada ${widget.totalFoods} makanan surplus '
                              'siap diselamatkan hari ini.'
                          : 'Belum ada makanan surplus hari ini.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        height: 20 / 14,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              GestureDetector(
                onTap: () => _openProfile(context),
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.secondaryContainer,
                          width: 2,
                        ),
                      ),
                      padding: const EdgeInsets.all(2),
                      child: _buildHomeAvatar(photo, photoUrl),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.surface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Avatar home: URL server → cache lokal → foto default.
  Widget _buildHomeAvatar(Uint8List? photo, String? photoUrl) {
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return CircleAvatar(
        backgroundColor: AppColors.surfaceContainerHigh,
        child: ClipOval(
          child: Image.network(
            photoUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) =>
                _buildLocalHomeAvatar(photo),
          ),
        ),
      );
    }

    return _buildLocalHomeAvatar(photo);
  }

  Widget _buildLocalHomeAvatar(Uint8List? photo) {
    if (photo != null) {
      return CircleAvatar(
        backgroundColor: AppColors.surfaceContainerHigh,
        backgroundImage: MemoryImage(photo),
      );
    }

    return const CircleAvatar(
      backgroundColor: AppColors.surfaceContainerHigh,
      backgroundImage: NetworkImage(
        'https://images.unsplash.com/photo-1633332755192-727a05c4013d?w=150&h=150&fit=crop&crop=faces',
      ),
    );
  }
}
