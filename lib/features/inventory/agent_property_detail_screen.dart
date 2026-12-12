import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/widgets/property_view_sections.dart';
import '../../models/property_model.dart';

class AgentPropertyDetailScreen extends StatefulWidget {
  final PropertyModel property;
  final PrivateOwnerModel? previewOwner;

  const AgentPropertyDetailScreen({
    super.key,
    required this.property,
    this.previewOwner,
  });

  @override
  State<AgentPropertyDetailScreen> createState() => _AgentPropertyDetailScreenState();
}

class _AgentPropertyDetailScreenState extends State<AgentPropertyDetailScreen> {
  late PropertyStatus _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.property.status;
  }

  void _shareToBuyerOnWhatsApp() {
    final publicUrl = 'https://taro-app.web.app/p/${widget.property.id}';
    final message = Uri.encodeComponent(
      '${widget.property.headline}\nPrice: ${widget.property.formattedPrice}\n\nView photos & details here:\n$publicUrl',
    );
    launchUrl(Uri.parse('https://wa.me/?text=$message'), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final prop = widget.property;
    final owner = widget.previewOwner ??
        PrivateOwnerModel(
          ownerName: 'Rajesh Nair',
          ownerPhone: '+91 98470 00000',
          privateNotes: 'Keys with caretaker; call 2 hrs prior.',
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Agent Property View')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          if (prop.photos.isNotEmpty)
            SizedBox(
              height: 220,
              child: PageView.builder(
                itemCount: prop.photos.length,
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    prop.photos[i],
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
            prop.formattedPrice,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.teal),
          ),
          const SizedBox(height: 4),
          Text(prop.headline, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          Row(
            children: PropertyStatus.values.map((st) {
              final selected = _currentStatus == st;
              final label = st == PropertyStatus.closed
                  ? (prop.transaction == TransactionType.rent ? 'Rented' : 'Sold')
                  : st.name[0].toUpperCase() + st.name.substring(1);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Center(child: Text(label)),
                    selected: selected,
                    onSelected: (_) => setState(() => _currentStatus = st),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lock, size: 16, color: Colors.amber.shade900),
                    const SizedBox(width: 6),
                    Text(
                      'OWNER DETAILS (HIDDEN WHEN SHARED)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.amber.shade900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(owner.ownerName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                        Text(owner.ownerPhone, style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                    if (owner.ownerPhone.isNotEmpty)
                      IconButton.filled(
                        onPressed: () => launchUrl(Uri.parse('tel:${owner.ownerPhone}')),
                        icon: const Icon(Icons.call),
                      ),
                  ],
                ),
                if (owner.privateNotes.isNotEmpty) ...[
                  const Divider(height: 16),
                  Text(owner.privateNotes, style: const TextStyle(fontSize: 13)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (prop.videoUrl != null && prop.videoUrl!.isNotEmpty) ...[
            VideoPreviewCard(videoUrl: prop.videoUrl!),
            const SizedBox(height: 18),
          ],
          PropertySpecsGrid(property: prop),
          if (prop.publicNotes.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text('Description', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(prop.publicNotes, style: const TextStyle(fontSize: 14, height: 1.4)),
          ],
        ],
      ),
      bottomSheet: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1FAF38)),
              onPressed: _shareToBuyerOnWhatsApp,
              icon: const Icon(Icons.share),
              label: const Text(
                'Share Link on WhatsApp (Owner Hidden)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}