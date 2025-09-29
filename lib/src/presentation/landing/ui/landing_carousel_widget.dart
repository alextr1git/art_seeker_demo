import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../common/constants/dimens.dart';
import '../landing_carousel_images.dart';

class LandingCarousel extends StatefulWidget {
  const LandingCarousel();

  @override
  State<LandingCarousel> createState() => _LandingCarouselState();
}

class _LandingCarouselState extends State<LandingCarousel> {
  late final PageController _controller;
  int _current = 0;
  Timer? _timer;

  static const Duration _interval = Duration(seconds: 5);

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    if (landing_caroulsel_images.isNotEmpty) {
      _timer = Timer.periodic(_interval, (_) {
        if (!mounted) return;
        final int itemCount = landing_caroulsel_images.length;
        _current = (_current + 1) % itemCount;
        _controller.animateToPage(
          _current,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const List<String> images = landing_caroulsel_images;
    if (images.isEmpty) {
      return const SizedBox.shrink();
    }
    return ClipRRect(
      borderRadius: const BorderRadius.all(
        Radius.circular(AppDimens.padding40),
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: PageView.builder(
          controller: _controller,
          onPageChanged: (int index) => _current = index,
          itemCount: images.length,
          itemBuilder: (BuildContext context, int index) {
            final String url = images[index];
            return CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (BuildContext _, String __) => const Center(
                child: CircularProgressIndicator(),
              ),
              errorWidget: (BuildContext _, String __, Object ___) =>
                  const Center(
                child: Icon(Icons.broken_image),
              ),
            );
          },
        ),
      ),
    );
  }
}
