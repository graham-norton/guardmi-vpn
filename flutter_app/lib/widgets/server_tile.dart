import 'package:flutter/material.dart';
import '../models/vpn_server.dart';

class ServerTile extends StatelessWidget {
  final VpnServer server;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showLock;

  const ServerTile({
    super.key,
    required this.server,
    this.isSelected = false,
    required this.onTap,
    this.showLock = false,
  });

  Widget _buildSignalStrength() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        return Icon(
          Icons.signal_cellular_alt,
          size: 16,
          color: index < server.signalStrength
              ? const Color(0xFF00b59c)
              : Colors.grey.shade300,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.grey.shade100,
          radius: 24,
          child: Image.asset(
            'assets/images/flags/${server.flagIcon}.png',
            width: 32,
            height: 32,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.flag, color: Colors.grey);
            },
          ),
        ),
        title: Text(
          server.country,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              server.city,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            _buildSignalStrength(),
          ],
        ),
        trailing: showLock
            ? const Icon(Icons.lock, color: Colors.grey)
            : Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: isSelected ? const Color(0xFF00b59c) : Colors.grey,
              ),
        onTap: showLock ? null : onTap,
      ),
    );
  }
}
