import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/widgets/property_view_sections.dart';
import '../../models/property_model.dart';

class BuyerPropertyPage extends StatelessWidget {
  final PropertyModel property;
  const BuyerPropertyPage({super.key, required this.property});

  void _sendInterestToAgent() {
    final cleanPhone = property.agencyWhatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    final propUrl = 'https://taro-app.web.app/p/${property.id}';
    final text = Uri.encodeComponent(
      "Hi ${property.agencyName}, I'm interested in this property:\n${property.headline} (${property.formattedPrice})\n$propUrl",
    );
    launchUrl(Uri.parse('https://wa.me/$cleanPhone?text=$text'), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isUnavailable = property.status != PropertyStatus.available;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(property.agencyName, style: const TextStyle(fontSize: 16)),
        centerTitle: false,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              if (isUnavailable)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    property.status == PropertyStatus.hold
                        ? 'This property is currently on Hold.'
                        : 'This property is no longer available.',
                    style: TextStyle(color: Colors.red.shade800, fontWeight: FontWeight.w700),
                  ),
                ),
              if (property.photos.isNotEmpty)
                SizedBox(
                  height: 240,
                  child: PageView.builder(
                    itemCount: property.photos.length,
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        property.photos[i],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          alignment: Alignment.center,
                          child: const Icon(Icons.image_not_supported, size: 36),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                property.formattedPrice,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.teal),
              ),
              const SizedBox(height: 4),
              Text(property.headline, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
              const SizedBox(height: 18),
              if (property.videoUrl != null && property.videoUrl!.isNotEmpty) ...[
                VideoPreviewCard(videoUrl: property.videoUrl!),
                const SizedBox(height: 18),
              ],
              PropertySpecsGrid(property: property),
              if (property.publicNotes.isNotEmpty) ...[
                const SizedBox(height: 18),
                const Text('About this Property',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(property.publicNotes, style: const TextStyle(fontSize: 15, height: 1.5)),
              ],
            ],
          ),
        ),
      ),
      bottomSheet: SafeArea(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          color: Colors.white,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1FAF38)),
                  onPressed: _sendInterestToAgent,
                  icon: const Icon(Icons.chat),
                  label: const Text(
                    "I'm Interested — Message on WhatsApp",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}