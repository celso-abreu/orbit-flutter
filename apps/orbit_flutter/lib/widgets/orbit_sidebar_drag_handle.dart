import 'package:flutter/material.dart';

class OrbitSidebarDragHandle extends StatefulWidget {
  const OrbitSidebarDragHandle({
    super.key,
    required this.systemGestureInset,
    required this.onOpen,
  });

  final double systemGestureInset;
  final VoidCallback onOpen;

  @override
  State<OrbitSidebarDragHandle> createState() => _OrbitSidebarDragHandleState();
}

class _OrbitSidebarDragHandleState extends State<OrbitSidebarDragHandle> {
  static const _minimumDragDistance = 24.0;
  static const _minimumFlingVelocity = 250.0;
  double _dragDistance = 0;
  bool _opened = false;

  void _openIfNeeded() {
    if (_opened) return;
    _opened = true;
    widget.onOpen();
  }

  void _resetDrag() {
    _dragDistance = 0;
    _opened = false;
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: 0,
      width: 56,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onHorizontalDragStart: (_) => _resetDrag(),
        onHorizontalDragUpdate: (details) {
          _dragDistance += details.primaryDelta ?? 0;
          if (_dragDistance >= _minimumDragDistance) _openIfNeeded();
        },
        onHorizontalDragEnd: (details) {
          if (details.velocity.pixelsPerSecond.dx >= _minimumFlingVelocity) {
            _openIfNeeded();
          }
          _resetDrag();
        },
        onHorizontalDragCancel: _resetDrag,
      ),
    );
  }
}
