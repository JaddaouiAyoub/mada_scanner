import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/documents/domain/entities/document.dart';
import '../providers/repository_providers.dart';
import '../themes/app_theme.dart';

class FavoriteButton extends ConsumerStatefulWidget {
  final Document document;
  final double size;

  const FavoriteButton({super.key, required this.document, this.size = 24});

  @override
  ConsumerState<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends ConsumerState<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite() async {
    final newStatus = !widget.document.isFavorite;

    // Play animation
    _controller.forward(from: 0.0);

    final updatedDoc = widget.document.copyWith(isFavorite: newStatus);
    await ref.read(documentRepositoryProvider).updateDocument(updatedDoc);
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: IconButton(
        iconSize: widget.size,
        icon: Icon(
          widget.document.isFavorite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          color: widget.document.isFavorite
              ? AppColors.favorite
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        onPressed: _toggleFavorite,
      ),
    );
  }
}
