enum PropertyType { house, apartment, plot }

enum TransactionType { sale, rent }

enum PropertyStatus { available, hold, closed }

class PropertyLocation {
  final String locality;
  final double lat;
  final double lng;

  PropertyLocation({
    required this.locality,
    required this.lat,
    required this.lng,
  });

  factory PropertyLocation.fromMap(Map<String, dynamic> map) {
    return PropertyLocation(
      locality: map['locality'] ?? '',
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
    );
  }
}

class PropertyModel {
  final String id;
  final String agencyId;
  final String agencyName;
  final String agencyWhatsapp;
  final PropertyStatus status;
  final PropertyType type;
  final TransactionType transaction;
  final PropertyLocation location;
  final List<String> photos;
  final String? videoUrl;
  final String publicNotes;

  // House / Apartment specs
  final String? bhk;
  final String? furnishing;
  final String? floor;
  final String? parking;
  final List<String> amenities;

  // Rental specs
  final double? rentMonthly;
  final double? deposit;
  final bool? ownerStaying;
  final String? tenantPreference;

  // Sale specs
  final double? salePrice;

  // Plot specs
  final double? areaValue;
  final String? areaUnit;
  final double? pricePerCent;
  final bool? roadAccess;
  final String? ownership;

  PropertyModel({
    required this.id,
    required this.agencyId,
    required this.agencyName,
    required this.agencyWhatsapp,
    required this.status,
    required this.type,
    required this.transaction,
    required this.location,
    required this.photos,
    this.videoUrl,
    this.publicNotes = '',
    this.bhk,
    this.furnishing,
    this.floor,
    this.parking,
    this.amenities = const [],
    this.rentMonthly,
    this.deposit,
    this.ownerStaying,
    this.tenantPreference,
    this.salePrice,
    this.areaValue,
    this.areaUnit,
    this.pricePerCent,
    this.roadAccess,
    this.ownership,
  });

  String get headline {
    final txLabel = transaction == TransactionType.rent ? 'for Rent' : 'for Sale';
    if (type == PropertyType.plot) {
      final areaStr = areaValue != null ? '${_fmtNum(areaValue!)} ${areaUnit ?? 'Cent'} ' : '';
      return '${areaStr}Plot $txLabel in ${location.locality}';
    }
    final typeLabel = type == PropertyType.house ? 'House' : 'Apartment';
    final bhkStr = bhk != null ? '$bhk ' : '';
    return '$bhkStr$typeLabel $txLabel in ${location.locality}';
  }

  String get formattedPrice {
    if (transaction == TransactionType.rent && rentMonthly != null) {
      return '₹${_fmtNum(rentMonthly!)}/mo';
    }
    if (type == PropertyType.plot && pricePerCent != null) {
      return '₹${_formatIndianAmount(pricePerCent!)}/cent';
    }
    if (salePrice != null) {
      return '₹${_formatIndianAmount(salePrice!)}';
    }
    return 'Price on Request';
  }

  static String _fmtNum(double val) =>
      val % 1 == 0 ? val.toInt().toString() : val.toStringAsFixed(1);

  static String _formatIndianAmount(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')} L';
    }
    return amount.toInt().toString();
  }
}

class PrivateOwnerModel {
  final String ownerName;
  final String ownerPhone;
  final String privateNotes;

  PrivateOwnerModel({
    required this.ownerName,
    required this.ownerPhone,
    this.privateNotes = '',
  });
}