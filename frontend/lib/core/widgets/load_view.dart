import 'package:material_ui/material_ui.dart';

import '../state/load_view_model.dart';

/// Hiện vòng xoay khi đang tải, thông báo khi lỗi, và [builder] khi có dữ liệu.
class LoadView<T> extends StatelessWidget {
  const LoadView({super.key, required this.state, required this.onRetry, required this.builder});

  final LoadState<T> state;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => switch (state) {
    Loading() => const Padding(
      padding: .all(48),
      child: Center(child: CircularProgressIndicator()),
    ),
    LoadFailed(:final message) => Padding(
      padding: const .all(48),
      child: Column(
        spacing: 12,
        children: [
          Icon(Icons.cloud_off_outlined, size: 40, color: Theme.of(context).colorScheme.primary),
          Text(message, textAlign: .center),
          FilledButton(onPressed: onRetry, child: const Text('Thử lại')),
        ],
      ),
    ),
    Loaded(:final data) => builder(data),
  };
}
