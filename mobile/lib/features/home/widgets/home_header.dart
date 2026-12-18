import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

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

  @override
  void initState() {
    super.initState();
    _getUserLocation();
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
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications,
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
                      'Halo, ${widget.userName} 🌿',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff166534),
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Ada ${widget.totalFoods} makanan surplus siap diselamatkan hari ini.',
                    ),
                  ],
                ),
              ),

              GestureDetector(
                onTap: widget.onProfileTap,
                child: const CircleAvatar(
                  radius: 24,
                  child: Icon(
                    Icons.person,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
