import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/connection_status.dart';
import '../utils/animation_constants.dart';

/// Animated VPN Connect Button
///
/// Large circular button with animations for different connection states:
/// - Disconnected: Pulsing subtle animation
/// - Connecting: Spinning animation
/// - Connected: Success pulse
/// - Error: Shake animation

class AnimatedVPNButton extends StatefulWidget {
  final ConnectionStatus status;
  final VoidCallback onTap;
  final Color? activeColor;
  final Color? inactiveColor;

  const AnimatedVPNButton({
    super.key,
    required this.status,
    required this.onTap,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  State<AnimatedVPNButton> createState() => _AnimatedVPNButtonState();
}

class _AnimatedVPNButtonState extends State<AnimatedVPNButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _connectingController;
  late AnimationController _scaleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for disconnected state
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Connecting animation (rotation)
    _connectingController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Scale animation for press
    _scaleController = AnimationController(
      duration: AnimationConstants.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _scaleController,
        curve: Curves.easeInOut,
      ),
    );

    _updateAnimation();
  }

  @override
  void didUpdateWidget(AnimatedVPNButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    switch (widget.status) {
      case ConnectionStatus.disconnected:
        _pulseController.repeat(reverse: true);
        _connectingController.stop();
        break;
      case ConnectionStatus.connecting:
      case ConnectionStatus.disconnecting:
        _pulseController.stop();
        _connectingController.repeat();
        break;
      case ConnectionStatus.connected:
        _pulseController.stop();
        _connectingController.stop();
        // Success pulse
        _pulseController.forward().then((_) {
          _pulseController.reverse();
        });
        break;
      case ConnectionStatus.error:
        _pulseController.stop();
        _connectingController.stop();
        break;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _connectingController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Color _getColor() {
    switch (widget.status) {
      case ConnectionStatus.connected:
        return widget.activeColor ?? const Color(0xFF00b59c);
      case ConnectionStatus.connecting:
      case ConnectionStatus.disconnecting:
        return Colors.orange;
      case ConnectionStatus.error:
        return Colors.red;
      case ConnectionStatus.disconnected:
      default:
        return widget.inactiveColor ?? Colors.grey;
    }
  }

  IconData _getIcon() {
    switch (widget.status) {
      case ConnectionStatus.connected:
        return Icons.vpn_lock;
      case ConnectionStatus.connecting:
      case ConnectionStatus.disconnecting:
        return Icons.sync;
      case ConnectionStatus.error:
        return Icons.error_outline;
      case ConnectionStatus.disconnected:
      default:
        return Icons.vpn_key_off;
    }
  }

  String _getStatusText() {
    switch (widget.status) {
      case ConnectionStatus.connected:
        return 'Connected';
      case ConnectionStatus.connecting:
        return 'Connecting...';
      case ConnectionStatus.disconnecting:
        return 'Disconnecting...';
      case ConnectionStatus.error:
        return 'Connection Failed';
      case ConnectionStatus.disconnected:
      default:
        return 'Tap to Connect';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();

    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) {
        _scaleController.reverse();
        HapticFeedback.mediumImpact();
        widget.onTap();
      },
      onTapCancel: () => _scaleController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main button with animations
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer pulse ring
                if (widget.status == ConnectionStatus.disconnected ||
                    widget.status == ConnectionStatus.connected)
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withOpacity(0.2),
                      ),
                    ),
                  ),

                // Inner button
                AnimatedContainer(
                  duration: AnimationConstants.medium,
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: widget.status == ConnectionStatus.connecting ||
                          widget.status == ConnectionStatus.disconnecting
                      ? RotationTransition(
                          turns: _connectingController,
                          child: Icon(
                            _getIcon(),
                            size: 64,
                            color: Colors.white,
                          ),
                        )
                      : Icon(
                          _getIcon(),
                          size: 64,
                          color: Colors.white,
                        ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Status text
            AnimatedSwitcher(
              duration: AnimationConstants.medium,
              child: Text(
                _getStatusText(),
                key: ValueKey(widget.status),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
