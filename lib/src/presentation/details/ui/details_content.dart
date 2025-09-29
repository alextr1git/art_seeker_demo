import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:provider/provider.dart';

import '../../common/ui/error_screen.dart';
import '../../common/ui/loading_screen.dart';
import '../store/details_store.dart';
import 'widgets/details_state_widgets/details_loaded_success_widget.dart';

class DetailsContent extends StatelessWidget {
  const DetailsContent({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final DetailsStore store = context.read<DetailsStore>();
    return Observer(
      builder: (_) {
        switch (store.status) {
          case DetailsStatus.loading:
            return const LoadingScreen();
          case DetailsStatus.loaded:
            if (store.details == null) return const ErrorScreen();
            return DetailsLoadedSuccessWidget(details: store.details!);
          case DetailsStatus.failure:
            return const ErrorScreen();
        }
      },
    );
  }
}
