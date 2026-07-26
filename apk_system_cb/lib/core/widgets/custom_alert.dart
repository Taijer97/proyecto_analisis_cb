import 'package:flutter/material.dart';

enum AlertType { info, success, warning, error }

class CustomAlert {
  static void show(
    BuildContext context, {
    required String title,
    required String message,
    AlertType type = AlertType.info,
    IconData? icon,
    Duration duration = const Duration(seconds: 4),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    final config = _getConfig(type);

    entry = OverlayEntry(
      builder: (context) => _AnimatedAlert(
        title: title,
        message: message,
        icon: icon ?? config.icon,
        gradientColors: config.gradientColors,
        iconColor: config.iconColor,
        iconBgColor: config.iconBgColor,
        duration: duration,
        actionLabel: actionLabel,
        onAction: onAction,
        onDismiss: () => entry.remove(),
      ),
    );

    overlay.insert(entry);
  }

  static _AlertConfig _getConfig(AlertType type) {
    switch (type) {
      case AlertType.info:
        return _AlertConfig(
          icon: Icons.info_outline_rounded,
          gradientColors: [const Color(0xFF1691D5), const Color(0xFF0D7BC5)],
          iconColor: const Color(0xFF1691D5),
          iconBgColor: const Color(0xFF1691D5).withValues(alpha: 0.15),
        );
      case AlertType.success:
        return _AlertConfig(
          icon: Icons.check_circle_outline_rounded,
          gradientColors: [const Color(0xFF10B981), const Color(0xFF059669)],
          iconColor: const Color(0xFF10B981),
          iconBgColor: const Color(0xFF10B981).withValues(alpha: 0.15),
        );
      case AlertType.warning:
        return _AlertConfig(
          icon: Icons.warning_amber_rounded,
          gradientColors: [const Color(0xFFF59E0B), const Color(0xFFD97706)],
          iconColor: const Color(0xFFF59E0B),
          iconBgColor: const Color(0xFFF59E0B).withValues(alpha: 0.15),
        );
      case AlertType.error:
        return _AlertConfig(
          icon: Icons.error_outline_rounded,
          gradientColors: [const Color(0xFFEF4444), const Color(0xFFDC2626)],
          iconColor: const Color(0xFFEF4444),
          iconBgColor: const Color(0xFFEF4444).withValues(alpha: 0.15),
        );
    }
  }
}

class _AlertConfig {
  final IconData icon;
  final List<Color> gradientColors;
  final Color iconColor;
  final Color iconBgColor;

  const _AlertConfig({
    required this.icon,
    required this.gradientColors,
    required this.iconColor,
    required this.iconBgColor,
  });
}

class _AnimatedAlert extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final List<Color> gradientColors;
  final Color iconColor;
  final Color iconBgColor;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismiss;

  const _AnimatedAlert({
    required this.title,
    required this.message,
    required this.icon,
    required this.gradientColors,
    required this.iconColor,
    required this.iconBgColor,
    required this.duration,
    this.actionLabel,
    this.onAction,
    required this.onDismiss,
  });

  @override
  State<_AnimatedAlert> createState() => _AnimatedAlertState();
}

class _AnimatedAlertState extends State<_AnimatedAlert>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration + const Duration(milliseconds: 600),
    );

    _slideAnimation = Tween<double>(begin: -80, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.15, curve: Curves.easeOutCubic),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.12, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.18, curve: Curves.elasticOut),
      ),
    );

    final totalMs =
        (widget.duration + const Duration(milliseconds: 600)).inMilliseconds;
    final progressStart = 300 / totalMs;
    final progressEnd = (totalMs - 300) / totalMs;

    _progressAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(progressStart, progressEnd, curve: Curves.linear),
      ),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _dismiss();
      }
    });
  }

  void _dismiss() {
    widget.onDismiss();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          top: MediaQuery.of(context).padding.top + 12 + _slideAnimation.value,
          left: 16,
          right: 16,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onVerticalDragEnd: (details) {
                    if (details.primaryVelocity != null &&
                        details.primaryVelocity! < -100) {
                      _dismiss();
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2235),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.gradientColors[0].withValues(alpha: 0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: widget.gradientColors[0].withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Animated icon container
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: widget.iconBgColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  widget.icon,
                                  color: widget.iconColor,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Text content
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.message,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.75),
                                        fontSize: 11.5,
                                        height: 1.3,
                                      ),
                                    ),
                                    if (widget.actionLabel != null) ...[
                                      const SizedBox(height: 4),
                                      GestureDetector(
                                        onTap: () {
                                          widget.onAction?.call();
                                          _dismiss();
                                        },
                                        child: Text(
                                          widget.actionLabel!,
                                          style: TextStyle(
                                            color: widget.gradientColors[0],
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              // Close button
                              GestureDetector(
                                onTap: _dismiss,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 4),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: Colors.white.withValues(alpha: 0.4),
                                    size: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Progress bar
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                          child: SizedBox(
                            height: 2,
                            child: LinearProgressIndicator(
                              value: _progressAnimation.value,
                              backgroundColor: Colors.white.withValues(alpha: 0.05),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                widget.gradientColors[0].withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
