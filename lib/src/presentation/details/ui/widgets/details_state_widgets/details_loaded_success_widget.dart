import 'package:flutter/material.dart';

import '../../../../../data/models/details/art_details.dart';
import '../../../../common/constants/app_constants.dart';
import '../../../../common/constants/dimens.dart';
import '../html_section.dart';
import '../row_text_section.dart';
import '../text_section.dart';

class DetailsLoadedSuccessWidget extends StatelessWidget {
  final ArtDetails details;

  const DetailsLoadedSuccessWidget({
    required this.details,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.padding16),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(AppDimens.padding8),
                ),
                child: Image.network(
                  details.fullImageUrl,
                  errorBuilder: (BuildContext context, Object exception, StackTrace? stackTrace) {
                    return const Icon(Icons.image_not_supported);
                  },
                ),
              ),
              const SizedBox(height: AppDimens.padding20),
              Text(
                details.title,
                style: textTheme.headlineMedium,
              ),
              TextSection(
                value: details.date,
                style: textTheme.titleLarge,
              ),
              TextSection(
                value: details.artist,
                style: textTheme.labelLarge,
              ),
              RowTextSection(
                values: <String?>[
                  details.gallery,
                  details.department,
                ],
                style: textTheme.labelLarge,
              ),
              HTMLSection(
                text: details.description,
                ignoredTags: AppConstants.IGNORED_TAGS,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
