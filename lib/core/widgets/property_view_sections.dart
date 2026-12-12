import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/property_model.dart';

class VideoPreviewCard extends StatelessWidget {
  final String videoUrl;
  const VideoPreviewCard({super.key, required this.videoUrl});

  String? _extractYoutubeId(String url) {
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?|shorts)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    );
    return regExp.firstMatch(url)?.group(1);
  }

  @override
  Widget build(BuildContext context) {
    final ytId = _extractYoutubeId(videoUrl);
    final isInsta = videoUrl.toLowerCase().contains('instagram.com');

    return InkWell(
      onTap: () => launchUrl(Uri.parse(videoUrl), mode: LaunchMode.externalApplication),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ytId != null
                  ? Image.network(
                      'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
                      width: 96,
                      height: 60,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 96,
                      height: 60,
                      color: isInsta ? Colors.pink.shade50 : Colors.blueGrey.shade50,
                      child: Icon(
                        Icons.play_circle_fill,
                        size: 34,
                        color: isInsta ? Colors.pink : Colors.red,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ytId != null
                        ? 'YouTube Walkthrough'
                        : isInsta
                            ? 'Instagram Reel Video'
                            : 'Property Video Tour',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap to watch video',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                ],
              ),
            ),
            const Icon(Icons.open_in_new, size: 20),
          ],
        ),
      ),
    );
  }
}

class PropertySpecsGrid extends StatelessWidget {
  final PropertyModel property;
  const PropertySpecsGrid({super.key, required this.property});

  List<MapEntry<String, String>> _buildSpecItems() {
    final items = <MapEntry<String, String>>[];

    if (property.type == PropertyType.plot) {
      if (property.areaValue != null) {
        items.add(MapEntry('Area', '${property.areaValue} ${property.areaUnit ?? 'Cent'}'));
      }
      if (property.pricePerCent != null) {
        items.add(MapEntry('Rate', property.formattedPrice));
      }
      if (property.roadAccess != null) {
        items.add(MapEntry('Road Access', property.roadAccess! ? 'Yes' : 'No'));
      }
      if (property.ownership != null) {
        items.add(MapEntry('Ownership', property.ownership!));
      }
      return items;
    }

    if (property.bhk != null) items.add(MapEntry('Configuration', property.bhk!));
    if (property.furnishing != null) items.add(MapEntry('Furnishing', property.furnishing!));
    if (property.floor != null) items.add(MapEntry('Floor', property.floor!));
    if (property.parking != null) items.add(MapEntry('Parking', property.parking!));

    if (property.transaction == TransactionType.rent) {
      if (property.deposit != null) {
        items.add(MapEntry('Deposit', '₹${property.deposit!.toInt()}'));
      }
      if (property.ownerStaying != null) {
        items.add(MapEntry('Owner Staying', property.ownerStaying! ? 'Yes' : 'No'));
      }
      if (property.tenantPreference != null) {
        items.add(MapEntry('Preferred Tenant', property.tenantPreference!));
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final specs = _buildSpecItems();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: specs.map((entry) {
            return Container(
              width: (MediaQuery.of(context).size.width - 44) / 2,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.key, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  const SizedBox(height: 4),
                  Text(entry.value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }).toList(),
        ),
        if (property.amenities.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text('Amenities', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: property.amenities
                .map((a) => Chip(
                      label: Text(a, style: const TextStyle(fontSize: 13)),
                      backgroundColor: Colors.teal.shade50,
                      side: BorderSide.none,
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }
}