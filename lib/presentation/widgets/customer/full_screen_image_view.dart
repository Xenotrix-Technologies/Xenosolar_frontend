import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:flutter/material.dart';

// 1. First, create a new widget for the full screen image view
class FullScreenImageView extends StatefulWidget {
  final String imagePath;

  const FullScreenImageView({
    super.key,
    required this.imagePath,
  });

  @override
  State<FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<FullScreenImageView> {
  final TransformationController _transformationController =
      TransformationController();
  double _currentScale = 1.0;

  void _zoomIn() {
    setState(() {
      _currentScale = _currentScale + 0.5;
      if (_currentScale > 5.0) _currentScale = 5.0;
      _updateTransformationController();
    });
  }

  void _zoomOut() {
    setState(() {
      _currentScale = _currentScale - 0.5;
      if (_currentScale < 0.5) _currentScale = 0.5;
      _updateTransformationController();
    });
  }

  void _resetZoom() {
    setState(() {
      _currentScale = 1.0;
      _transformationController.value = Matrix4.identity();
    });
  }

  void _updateTransformationController() {
    final Matrix4 matrix = Matrix4.identity()
      ..scale(_currentScale, _currentScale);
    _transformationController.value = matrix;
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        iconTheme: const IconThemeData(color: AppColors.surfaceLight),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_in, color: AppColors.surfaceLight),
            onPressed: _zoomIn,
            tooltip: 'Zoom In',
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out, color: AppColors.surfaceLight),
            onPressed: _zoomOut,
            tooltip: 'Zoom Out',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.surfaceLight),
            onPressed: _resetZoom,
            tooltip: 'Reset Zoom',
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          transformationController: _transformationController,
          minScale: 0.5,
          maxScale: 5.0,
          onInteractionEnd: (details) {
            // Update current scale after gesture interaction
            final scale = _transformationController.value.getMaxScaleOnAxis();
            if (scale != _currentScale) {
              setState(() {
                _currentScale = scale;
              });
            }
          },
          child: Image.network(
            widget.imagePath,
            fit: BoxFit.contain,
            loadingBuilder: (BuildContext context, Widget child,
                ImageChunkEvent? loadingProgress) {
              if (loadingProgress == null) {
                return child;
              } else {
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            (loadingProgress.expectedTotalBytes ?? 1)
                        : null,
                    color: AppColors.surfaceLight,
                  ),
                );
              }
            },
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) {
              return Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.width * 0.8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: AppColors.greyMid.withValues(alpha: 0.2),
                ),
                child: const Icon(Icons.hide_image_outlined,
                    color: AppColors.surfaceLight, size: 50),
              );
            },
          ),
        ),
      ),
    );
  }
}

