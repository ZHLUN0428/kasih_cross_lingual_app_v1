import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactCard extends StatefulWidget {
  final Map<String, String> contact;
  const ContactCard({super.key, required this.contact});

  @override
  State<ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<ContactCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _scale = Tween<double>(begin: 1.0, end: 0.95)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDetailDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(widget.contact['Name'] ?? ""),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.contact['Position'] != null)
                Text("職稱：${widget.contact['Position']}"),
              if (widget.contact['Introduction'] != null)
                Text("專長：${widget.contact['Introduction']}"),
              if (widget.contact['Email'] != null)
                Text("Email：${widget.contact['Email']}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("SETTINGS_ABOUT_US_CANCEL".tr()),
            ),
            if (widget.contact['Email'] != null)
              TextButton(
                onPressed: () async {
                  final uri = Uri(
                    scheme: "mailto",
                    path: widget.contact['Email'],
                  );
                  await launchUrl(uri);
                },
                child: Text("SETTINGS_ABOUT_US_CONTACT".tr()),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double contextWidth = MediaQuery.of(context).size.width;
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          _showDetailDialog();
        },
        onTapCancel: () => _controller.reverse(),
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: SizedBox(
            width: contextWidth * 0.3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundImage: widget.contact['PictUrl']!.isNotEmpty
                      ? AssetImage(widget.contact['PictUrl']!)
                      : null,
                  radius: contextWidth * 0.1,
                ),
                const SizedBox(height: 8),
                Text(widget.contact['Name'] ?? "",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
