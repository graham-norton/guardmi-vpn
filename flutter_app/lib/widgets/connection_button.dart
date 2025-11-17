import 'package:flutter/material.dart';
import '../models/connection_status.dart';
import '../app/themes/app_theme.dart';

class ConnectionButton extends StatefulWidget {
  final ConnectionStatus status;
  final VoidCallback onPressed;
  final bool isLoading;

  const ConnectionButton({
    super.key,
    required this.status,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  State<ConnectionButton> createState() => _ConnectionButtonState();
}

class _ConnectionButtonState extends State<ConnectionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(ConnectionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.status.isConnected && !oldWidget.status.isConnected) {
      _rotationController.forward();
    } else if (!widget.status.isConnected && oldWidget.status.isConnected) {
      _rotationController.reverse();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = AppTheme.getConnectionGradient(widget.status.displayName);

    return GestureDetector(
      onTap: widget.isLoading ? null : widget.onPressed,
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: widget.isLoading
              ? const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                )
              : RotationTransition(
                  turns: Tween(begin: 0.0, end: 0.5).animate(_rotationController),
                  child: Icon(
                    widget.status.isConnected ? Icons.power_off : Icons.power_settings_new,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
