import 'package:material_ui/material_ui.dart';

import '../api/page_data.dart';

/// Thanh chuyển trang dưới danh sách; chỉ có một trang thì ẩn.
class PageBar extends StatelessWidget {
  const PageBar({super.key, required this.data, required this.onChanged});

  final PageData<Object?> data;
  final void Function(int page) onChanged;

  @override
  Widget build(BuildContext context) {
    if (data.pageCount <= 1) return const SizedBox.shrink();
    final first = data.page * data.size + 1;
    void go(int page) {
      Scrollable.maybeOf(context)?.position.jumpTo(0);
      onChanged(page);
    }

    return Row(
      children: [
        Expanded(child: Text('$first–${first + data.items.length - 1} trong ${data.total}')),
        IconButton(
          tooltip: 'Trang trước',
          onPressed: data.page == 0 ? null : () => go(data.page - 1),
          icon: const Icon(Icons.chevron_left),
        ),
        Text('${data.page + 1} / ${data.pageCount}', style: const TextStyle(fontWeight: .w600)),
        IconButton(
          tooltip: 'Trang sau',
          onPressed: data.page + 1 >= data.pageCount ? null : () => go(data.page + 1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
