import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme_extensions.dart';
import 'app_empty_view.dart';
import 'app_error_view.dart';
import 'app_loading_view.dart';

/// Wraps `AsyncValue<T>` into the three baseline states (UIUX §5.1).
class AppStateView<T> extends StatelessWidget {
  const AppStateView({
    required this.value,
    required this.builder,
    this.isEmpty,
    this.emptyMessage,
    this.errorMessage,
    this.onRetry,
    this.emptyActionLabel,
    super.key,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final String? emptyMessage;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String? emptyActionLabel;

  @override
  Widget build(BuildContext context) {
    return value.when(
      loading: () => const AppLoadingView(),
      error: (Object error, StackTrace stack) => AppErrorView(
        message: errorMessage ?? context.foundationL10n.fallbackErrorGeneric,
        onRetry: onRetry,
      ),
      data: (T data) {
        if (isEmpty?.call(data) ?? false) {
          return AppEmptyView(
            message: emptyMessage ?? context.foundationL10n.fallbackErrorGeneric,
            actionLabel: emptyActionLabel,
            onAction: onRetry,
          );
        }
        return builder(data);
      },
    );
  }
}
