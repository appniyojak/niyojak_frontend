import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

import '../helpers/static_data.dart' as Statics;

/// Complete location payload returned by [MapLocationPickerScreen].
/// Exposes coordinates, formatted address, parsed address components,
/// and the raw geocoder response so any caller can read whichever fields it needs.
class PickedMapLocation {
  final double latitude;
  final double longitude;
  final String address;
  final String? name;
  final String? houseNumber;
  final String? road;
  final String? neighbourhood;
  final String? suburb;
  final String? city;
  final String? district;
  final String? state;
  final String? postalCode;
  final String? country;
  final String? countryCode;
  final String? placeId;
  final Map<String, dynamic> addressDetails;
  final Map<String, dynamic> rawResponse;

  const PickedMapLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.name,
    this.houseNumber,
    this.road,
    this.neighbourhood,
    this.suburb,
    this.city,
    this.district,
    this.state,
    this.postalCode,
    this.country,
    this.countryCode,
    this.placeId,
    this.addressDetails = const {},
    this.rawResponse = const {},
  });

  LatLng get latLng => LatLng(latitude, longitude);

  String get latString => latitude.toStringAsFixed(6);

  String get lngString => longitude.toStringAsFixed(6);

  String get googleMapsDirectionsUrl => 'https://www.google.com/maps?saddr=My+Location&daddr=$latitude,$longitude';

  factory PickedMapLocation.fromGeocoderPayload({
    required double latitude,
    required double longitude,
    required Map<String, dynamic> payload,
    String fallbackAddress = '',
  }) {
    final rawAddr = payload['address'];
    final addrMap = rawAddr is Map ? Map<String, dynamic>.from(rawAddr) : <String, dynamic>{};

    String? pickFirst(List<String> keys) {
      for (final key in keys) {
        final v = addrMap[key]?.toString().trim();
        if (v != null && v.isNotEmpty) return v;
      }
      return null;
    }

    final displayName = (payload['display_name'] ?? '').toString().trim();
    final placeName = (payload['name'] ?? '').toString().trim();

    return PickedMapLocation(
      latitude: latitude,
      longitude: longitude,
      address: displayName.isNotEmpty ? displayName : fallbackAddress.trim(),
      name: placeName.isNotEmpty ? placeName : null,
      houseNumber: pickFirst(['house_number', 'building']),
      road: pickFirst(['road', 'pedestrian', 'street']),
      neighbourhood: pickFirst(['neighbourhood', 'quarter', 'residential']),
      suburb: pickFirst(['suburb', 'city_district', 'township']),
      city: pickFirst(['city', 'town', 'village', 'municipality', 'hamlet']),
      district: pickFirst(['state_district', 'county']),
      state: pickFirst(['state', 'region']),
      postalCode: pickFirst(['postcode']),
      country: pickFirst(['country']),
      countryCode: pickFirst(['country_code'])?.toUpperCase(),
      placeId: payload['place_id']?.toString(),
      addressDetails: Map.unmodifiable(addrMap),
      rawResponse: Map.unmodifiable(payload),
    );
  }

  Map<String, dynamic> toMap() => {
        'latitude': latitude,
        'longitude': longitude,
        'lat': latString,
        'lng': lngString,
        'address': address,
        'name': name,
        'houseNumber': houseNumber,
        'road': road,
        'neighbourhood': neighbourhood,
        'suburb': suburb,
        'city': city,
        'district': district,
        'state': state,
        'postalCode': postalCode,
        'country': country,
        'countryCode': countryCode,
        'placeId': placeId,
        'addressDetails': addressDetails,
        'rawResponse': rawResponse,
      };
}

/// Reusable Google Map location picker with place search, current-location snap,
/// center-pin selection, and full reverse-geocoded metadata.
class MapLocationPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final String? initialAddress;
  final String? title;
  final String? searchHint;
  final String? confirmButtonText;
  final String? countryCodes;
  final String language;
  final bool enableSearch;
  final bool enableCurrentLocationButton;
  final LatLng fallbackCenter;
  final double initialZoom;

  const MapLocationPickerScreen({
    Key? key,
    this.initialLocation,
    this.initialAddress,
    this.title,
    this.searchHint,
    this.confirmButtonText,
    this.countryCodes,
    this.language = 'en',
    this.enableSearch = true,
    this.enableCurrentLocationButton = true,
    this.fallbackCenter = const LatLng(21.1458, 79.0882),
    this.initialZoom = 16,
  }) : super(key: key);

  /// Convenience helper to open the picker and await the full [PickedMapLocation].
  static Future<PickedMapLocation?> pick(
    BuildContext context, {
    LatLng? initialLocation,
    String? initialAddress,
    String? title,
    String? searchHint,
    String? confirmButtonText,
    String? countryCodes,
    String language = 'en',
    bool enableSearch = true,
    bool enableCurrentLocationButton = true,
    LatLng fallbackCenter = const LatLng(21.1458, 79.0882),
    double initialZoom = 16,
  }) {
    return Navigator.of(context).push<PickedMapLocation>(
      MaterialPageRoute(
        builder: (_) => MapLocationPickerScreen(
          initialLocation: initialLocation,
          initialAddress: initialAddress,
          title: title,
          searchHint: searchHint,
          confirmButtonText: confirmButtonText,
          countryCodes: countryCodes,
          language: language,
          enableSearch: enableSearch,
          enableCurrentLocationButton: enableCurrentLocationButton,
          fallbackCenter: fallbackCenter,
          initialZoom: initialZoom,
        ),
      ),
    );
  }

  @override
  State<MapLocationPickerScreen> createState() => _MapLocationPickerScreenState();
}

class _MapLocationPickerScreenState extends State<MapLocationPickerScreen> {
  static const Map<String, String> _nominatimHeaders = {
    'User-Agent': 'niyojak_prod/1.0 (contact@niyojak.app)',
    'Accept': 'application/json',
  };

  final TextEditingController _searchCtrl = TextEditingController();
  GoogleMapController? _mapController;
  Timer? _debounceTimer;

  late LatLng _selectedLatLng;
  String _resolvedAddress = '';
  Map<String, dynamic> _resolvedPayload = const {};
  bool _isReverseGeocoding = false;
  bool _isSearchingPlaces = false;
  bool _isGettingCurrentLocation = false;
  bool _skipNextIdleGeocode = false;
  List<({String title, LatLng latLng, Map<String, dynamic> payload})> _searchResults = [];

  @override
  void initState() {
    super.initState();
    _selectedLatLng = widget.initialLocation ?? widget.fallbackCenter;
    _resolvedAddress = (widget.initialAddress ?? '').trim();

    if (widget.initialLocation != null) {
      if (_resolvedAddress.isNotEmpty) {
        _skipNextIdleGeocode = true;
      } else {
        _reverseGeocode(_selectedLatLng);
      }
    } else {
      _moveToCurrentLocation(silent: true);
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _moveToCurrentLocation({bool silent = false}) async {
    if (_isGettingCurrentLocation) return;
    setState(() => _isGettingCurrentLocation = true);
    try {
      final status = await Permission.location.request();
      if (!status.isGranted) {
        if (!silent && mounted) {
          Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
        }
        return;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!silent && mounted) {
          Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
        }
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      if (!mounted) return;
      final target = LatLng(pos.latitude, pos.longitude);
      await _animateTo(target, zoom: widget.initialZoom);
    } catch (e) {
      log('MapLocationPicker current location error: $e');
      if (!silent && mounted) {
        Statics.showToast(Statics.getLabel('unableToCompleteProcess'));
      }
    } finally {
      if (mounted) {
        setState(() => _isGettingCurrentLocation = false);
      }
    }
  }

  Future<void> _animateTo(LatLng target, {double? zoom}) async {
    _selectedLatLng = target;
    final targetZoom = zoom ?? widget.initialZoom;
    if (_mapController != null) {
      await _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: targetZoom),
        ),
      );
    } else if (!_skipNextIdleGeocode) {
      _reverseGeocode(target);
    }
  }

  Future<void> _searchPlaces() async {
    final query = _searchCtrl.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSearchingPlaces = true;
      _searchResults = [];
    });

    try {
      final params = <String, String>{
        'format': 'jsonv2',
        'q': query,
        'limit': '5',
        'addressdetails': '1',
        'accept-language': widget.language,
      };
      if (widget.countryCodes != null && widget.countryCodes!.trim().isNotEmpty) {
        params['countrycodes'] = widget.countryCodes!.trim();
      }
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', params);
      final resp = await http.get(uri, headers: _nominatimHeaders).timeout(const Duration(seconds: 8));
      if (!mounted) return;
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List) {
          final parsed = <({String title, LatLng latLng, Map<String, dynamic> payload})>[];
          for (final item in decoded) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);
              final lat = double.tryParse('${map['lat'] ?? ''}');
              final lon = double.tryParse('${map['lon'] ?? ''}');
              final name = (map['display_name'] ?? '').toString().trim();
              if (lat != null && lon != null && name.isNotEmpty) {
                parsed.add((title: name, latLng: LatLng(lat, lon), payload: map));
              }
            }
          }
          setState(() => _searchResults = parsed);
          if (parsed.isEmpty) {
            Statics.showToast(Statics.getLabel('NoSearchResultsFound', returnKey: true));
          }
        }
      }
    } catch (e) {
      log('Place search error: $e');
    } finally {
      if (mounted) {
        setState(() => _isSearchingPlaces = false);
      }
    }
  }

  Future<void> _reverseGeocode(LatLng target) async {
    if (!mounted) return;
    setState(() => _isReverseGeocoding = true);
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': target.latitude.toString(),
        'lon': target.longitude.toString(),
        'addressdetails': '1',
        'accept-language': widget.language,
      });
      final resp = await http.get(uri, headers: _nominatimHeaders).timeout(const Duration(seconds: 8));
      if (!mounted) return;
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is Map) {
          final payload = Map<String, dynamic>.from(decoded);
          final displayName = (payload['display_name'] ?? '').toString().trim();
          setState(() {
            _resolvedPayload = payload;
            if (displayName.isNotEmpty) {
              _resolvedAddress = displayName;
            }
          });
        }
      }
    } catch (e) {
      log('Reverse geocode error: $e');
    } finally {
      if (mounted) {
        setState(() => _isReverseGeocoding = false);
      }
    }
  }

  void _onCameraMove(CameraPosition position) {
    _selectedLatLng = position.target;
  }

  void _onCameraIdle() {
    if (_skipNextIdleGeocode) {
      _skipNextIdleGeocode = false;
      return;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 450), () {
      _reverseGeocode(_selectedLatLng);
    });
  }

  void _confirmSelection() {
    final result = PickedMapLocation.fromGeocoderPayload(
      latitude: _selectedLatLng.latitude,
      longitude: _selectedLatLng.longitude,
      payload: _resolvedPayload,
      fallbackAddress: _resolvedAddress,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final coordsText = '${_selectedLatLng.latitude.toStringAsFixed(6)}, ${_selectedLatLng.longitude.toStringAsFixed(6)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? Statics.getLabel('PickLocationOnMap', returnKey: true)),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedLatLng,
              zoom: widget.initialLocation != null ? widget.initialZoom : 12,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onCameraMove: _onCameraMove,
            onCameraIdle: _onCameraIdle,
            onTap: (latLng) {
              setState(() {
                _searchResults = [];
                _resolvedPayload = const {};
              });
              _animateTo(latLng);
            },
          ),

          // Center pin marker
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      size: 44,
                      color: primary,
                    ),
                    Container(
                      width: 8,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Search bar + results overlay
          if (widget.enableSearch)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Column(
                children: [
                  Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                    child: TextField(
                      controller: _searchCtrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _searchPlaces(),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: widget.searchHint ?? Statics.getLabel('SearchPlaceHint', returnKey: true),
                        prefixIcon: Icon(Icons.search_rounded, color: primary),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_searchCtrl.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _searchResults = []);
                                },
                              ),
                            if (_isSearchingPlaces)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            else
                              IconButton(
                                icon: Icon(Icons.arrow_forward_rounded, color: primary),
                                onPressed: _searchPlaces,
                              ),
                          ],
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                    ),
                  ),
                  if (_searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      constraints: const BoxConstraints(maxHeight: 220),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        itemCount: _searchResults.length,
                        separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (ctx, i) {
                          final item = _searchResults[i];
                          return ListTile(
                            dense: true,
                            leading: Icon(Icons.place_outlined, color: primary, size: 20),
                            title: Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                            onTap: () {
                              setState(() {
                                _resolvedAddress = item.title;
                                _resolvedPayload = item.payload;
                                _searchResults = [];
                              });
                              _skipNextIdleGeocode = true;
                              _animateTo(item.latLng, zoom: widget.initialZoom);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

          // Current location button + bottom address card
          Positioned(
            left: 12,
            right: 12,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.enableCurrentLocationButton) ...[
                  FloatingActionButton.small(
                    heroTag: 'map_picker_my_loc',
                    backgroundColor: Colors.white,
                    foregroundColor: primary,
                    onPressed: _isGettingCurrentLocation ? null : () => _moveToCurrentLocation(),
                    child: _isGettingCurrentLocation
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: primary),
                          )
                        : const Icon(Icons.my_location_rounded),
                  ),
                  const SizedBox(height: 10),
                ],
                Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on_rounded, size: 18, color: primary),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                Statics.getLabel('SelectedLocation', returnKey: true),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                            ),
                            /*
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                coordsText,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: primary,
                                ),
                              ),
                            ),*/
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_isReverseGeocoding)
                          Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                Statics.getLabel('FetchingAddress', returnKey: true),
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                              ),
                            ],
                          )
                        else
                          Text(
                            _resolvedAddress.isNotEmpty ? _resolvedAddress : coordsText,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Colors.black87,
                            ),
                          ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _confirmSelection,
                          icon: const Icon(Icons.check_rounded, size: 20),
                          label: Text(
                            widget.confirmButtonText ?? Statics.getLabel('ConfirmLocation', returnKey: true),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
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
