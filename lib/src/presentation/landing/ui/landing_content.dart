
import 'package:flutter/material.dart';

import '../../../navigation/router.dart';
import '../../common/constants/app_constants.dart';
import '../../common/constants/dimens.dart';
import 'animated_continue_button.dart';
import 'landing_carousel_widget.dart';

class LandingContent extends StatelessWidget {
  final AppRouter router;

  const LandingContent({
    required this.router,
    super.key,
  });

  void _handleContinueTap() {
    router.replaceNamed(AppConstants.SEARCH_ROUTE);
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimens.padding60,
            horizontal: AppDimens.padding20,
          ),
          child: Stack(fit: StackFit.expand, children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.padding100,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppDimens.padding40),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const LandingCarousel(), // your images
                    Container(
                      color:
                          Colors.black.withAlpha(160), // darkens the background
                    ),
                  ],
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Discover Unique Artworks',
                  style: textTheme.headlineMedium,
                ),
                const SizedBox(height: AppDimens.padding10),
                Text(
                  'Explore a world of creativity, browse diverse collections.\nYour next masterpiece awaits!',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: AppDimens.padding10),
                Text(
                  '🔍 Search artworks from museums worldwide\n'
                  '🖼️ Explore collections by theme, artist, or era\n'
                  '❤️ Save your favorites for later\n',
                  style: textTheme.bodyLarge,
                ),
                SizedBox(
                  height: AppDimens.padding50,
                  width: AppDimens.padding250,
                  child: AnimatedContinueButton(
                    onTap: _handleContinueTap,
                  ),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}
