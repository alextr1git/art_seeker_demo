import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';

import '../../../../common/ui/error_screen.dart';
import '../../../../common/ui/loading_screen.dart';
import '../../../store/search_store.dart';
import 'search_idle_widget.dart';
import 'search_success_widget.dart';

class SearchPreviewWidget extends StatelessWidget {
  const SearchPreviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final SearchStore store = context.read<SearchStore>();
    return Observer(
      builder: (_) {
        switch (store.status) {
          case SearchStatus.idle:
            return const SearchIdleWidget();
          case SearchStatus.loading:
            return const LoadingScreen();
          case SearchStatus.failure:
            return const ErrorScreen();
          case SearchStatus.success:
            return SearchSuccessWidget(
              artPreviews: store.artPreviews.toList(),
              paginationStatus: store.paginationStatus,
              hasReachedEnd: store.hasReachedEnd,
              isEmpty: store.pagination?.total == 0,
            );
        }
      },
    );
  }
}
