import 'package:material_ui/material_ui.dart';

import '../../core/utils/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import 'invoice.dart';

enum _Period {
  all('Mọi lúc'),
  today('Hôm nay'),
  last7Days('7 ngày qua'),
  thisMonth('Tháng này'),
  lastMonth('Tháng trước'),
  thisYear('Năm nay'),
  custom('Chọn khoảng ngày…');

  const _Period(this.label);
  final String label;

  /// Khoảng ngày tính từ hôm nay; null với [all] và [custom].
  DateTimeRange? range(DateTime now) {
    final today = DateUtils.dateOnly(now);
    return switch (this) {
      all || custom => null,
      .today => DateTimeRange(start: today, end: today),
      last7Days => DateTimeRange(start: DateUtils.addDaysToDate(today, -6), end: today),
      thisMonth => DateTimeRange(
        start: DateTime(now.year, now.month),
        end: DateTime(now.year, now.month + 1, 0),
      ),
      lastMonth => DateTimeRange(
        start: DateTime(now.year, now.month - 1),
        end: DateTime(now.year, now.month, 0),
      ),
      thisYear => DateTimeRange(start: DateTime(now.year), end: DateTime(now.year, 12, 31)),
    };
  }
}

/// Bộ lọc hóa đơn theo trạng thái, thời gian, thanh toán và số tiền; dùng cùng lúc được.
/// Mỗi thay đổi hợp lệ được báo qua [onChanged].
class InvoiceSearchBar extends StatefulWidget {
  const InvoiceSearchBar({super.key, required this.onChanged});

  final void Function(InvoiceFilter filter) onChanged;

  @override
  State<InvoiceSearchBar> createState() => _InvoiceSearchBarState();
}

class _InvoiceSearchBarState extends State<InvoiceSearchBar> {
  final _totalText = TextEditingController();
  InvoiceStatus? _status;
  bool _overdue = false;
  String? _payment;
  double? _total;
  _Period _period = .all;
  DateTimeRange? _range;

  // Tăng lên để ô chọn hiện lại đúng giá trị khi xóa bộ lọc hoặc hủy chọn ngày
  int _version = 0;

  bool get _totalInvalid => _totalText.text.trim().isNotEmpty && _total == null;
  bool get _canClear => _filter.isActive || _totalInvalid;

  InvoiceFilter get _filter => InvoiceFilter(
    status: _status,
    payment: _payment,
    total: _total,
    created: _range,
    overdue: _overdue,
  );

  @override
  void dispose() {
    _totalText.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(change);
    widget.onChanged(_filter);
  }

  void _clear() => _update(() {
    _totalText.clear();
    _status = null;
    _overdue = false;
    _payment = null;
    _total = null;
    _period = .all;
    _range = null;
    _version++;
  });

  Future<void> _changePeriod(_Period period) async {
    if (period != .custom) {
      return _update(() {
        _period = period;
        _range = period.range(.now());
      });
    }
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (!mounted) return;
    if (range == null) return setState(() => _version++); // hủy thì giữ lựa chọn cũ
    _update(() {
      _period = .custom;
      _range = range;
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clear = TextButton.icon(
      onPressed: _clear,
      icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
      label: const Text('Xóa bộ lọc'),
    );
    return Column(
      crossAxisAlignment: .start,
      spacing: 12,
      children: [
        _buildStatus(),
        if (context.isPhone) ...[
          _buildPeriod(),
          Row(
            crossAxisAlignment: .start,
            spacing: 12,
            children: [
              Expanded(child: _buildPayment()),
              Expanded(child: _buildTotal()),
            ],
          ),
          if (_canClear) clear,
        ] else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(width: 260, child: _buildPeriod()),
              SizedBox(width: 190, child: _buildPayment()),
              SizedBox(width: 190, child: _buildTotal()),
              if (_canClear) clear,
            ],
          ),
      ],
    );
  }

  Widget _buildStatus() => Wrap(
    spacing: 8,
    children: [
      for (final status in [null, ...InvoiceStatus.values])
        ChoiceChip(
          label: Text(status?.value ?? 'Tất cả'),
          selected: _status == status,
          showCheckmark: false,
          onSelected: (_) => _update(() => _status = status),
        ),
      FilterChip(
        label: const Text('Quá hạn'),
        selected: _overdue,
        onSelected: (selected) => _update(() => _overdue = selected),
      ),
    ],
  );

  Widget _buildPeriod() => DropdownButtonFormField<_Period>(
    key: ValueKey('period$_version'),
    initialValue: _period,
    isExpanded: true,
    decoration: const InputDecoration(
      labelText: 'Thời gian',
      prefixIcon: Icon(Icons.calendar_month_outlined),
    ),
    // Đã chọn khoảng ngày riêng thì hiện luôn khoảng đó
    selectedItemBuilder: (_) => [
      for (final period in _Period.values)
        Align(
          alignment: .centerLeft,
          child: Text(switch (_range) {
            final range? when period == .custom => '${range.start.asDate} – ${range.end.asDate}',
            _ => period.label,
          }, overflow: .ellipsis),
        ),
    ],
    items: [
      for (final period in _Period.values)
        DropdownMenuItem(value: period, child: Text(period.label)),
    ],
    onChanged: (period) => _changePeriod(period!),
  );

  Widget _buildPayment() => DropdownButtonFormField<String?>(
    key: ValueKey('payment$_version'),
    initialValue: _payment,
    isExpanded: true,
    decoration: const InputDecoration(labelText: 'Thanh toán'),
    items: [
      const DropdownMenuItem(value: null, child: Text('Tất cả')),
      for (final payment in paymentMethods)
        DropdownMenuItem(
          value: payment,
          child: Text(payment, overflow: .ellipsis),
        ),
    ],
    onChanged: (payment) => _update(() => _payment = payment),
  );

  Widget _buildTotal() => TextField(
    controller: _totalText,
    keyboardType: .number,
    onChanged: (text) => _update(() => _total = parseAmount(text)),
    decoration: InputDecoration(
      labelText: 'Số tiền',
      hintText: '3.600.000',
      suffixText: '₫',
      errorText: _totalInvalid ? 'Không hợp lệ' : null,
    ),
  );
}
