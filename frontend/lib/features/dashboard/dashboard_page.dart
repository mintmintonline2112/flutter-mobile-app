import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/theme.dart';
import '../../core/utils/breakpoints.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/bar_chart.dart';
import '../../core/widgets/load_view.dart';
import '../../core/widgets/stat_cards.dart';
import '../invoices/overdue_badge.dart';
import 'dashboard.dart';
import 'dashboard_view_model.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.api});

  final ApiClient api;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final _model = DashboardViewModel(widget.api)..load();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Tổng quan',
    children: [
      ListenableBuilder(
        listenable: _model,
        builder: (context, _) =>
            LoadView(state: _model.state, onRetry: _model.load, builder: _buildContent),
      ),
    ],
  );

  Widget _buildContent(Dashboard data) {
    final revenue = _Section(
      title: 'Doanh thu 6 tháng gần nhất',
      child: BarChart(
        items: [for (final m in data.byMonth) (label: 'T${m.month.month}', value: m.revenue)],
        formatShort: (value) => value.asShortMoney,
        formatFull: (value) => value.asMoney,
      ),
    );
    final status = _Section(
      title: 'Hóa đơn theo trạng thái',
      child: _StatusList(items: data.byStatus, invoiceCount: data.invoiceCount),
    );
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        StatCards([
          (
            label: 'Đã thu',
            value: data.revenue.asMoney,
            icon: Icons.payments_outlined,
            tone: .brand,
          ),
          (
            label: 'Chờ thanh toán',
            value: data.pending.asMoney,
            icon: Icons.schedule,
            tone: .highlight,
          ),
          (
            label: 'Khách hàng',
            value: '${data.customerCount}',
            icon: Icons.people_outline,
            tone: .plain,
          ),
          (
            label: 'Hóa đơn',
            value: '${data.invoiceCount}',
            icon: Icons.receipt_long_outlined,
            tone: .plain,
          ),
        ]),
        if (data.overdueCount > 0)
          _Section(
            title: 'Quá hạn · ${data.overdueCount} hóa đơn · ${data.overdueTotal.asMoney}',
            titleColor: Theme.of(context).colorScheme.error,
            child: Column(
              children: [
                for (final invoice in data.longestOverdue)
                  ListTile(
                    contentPadding: .zero,
                    title: Text(invoice.customerName, style: const TextStyle(fontWeight: .w600)),
                    subtitle: Align(alignment: .centerLeft, child: OverdueBadge(invoice.days)),
                    trailing: Text(
                      invoice.total.asMoney,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    onTap: () => context.go('/customers/${invoice.customerId}'),
                  ),
              ],
            ),
          ),
        if (context.isPhone) ...[
          revenue,
          status,
        ] else
          Row(
            crossAxisAlignment: .start,
            spacing: 16,
            children: [
              Expanded(flex: 3, child: revenue),
              Expanded(flex: 2, child: status),
            ],
          ),
        _Section(
          title: 'Khách hàng mua nhiều nhất',
          child: data.topCustomers.isEmpty
              ? const Text('Chưa có hóa đơn nào')
              : Column(
                  children: [
                    for (final (index, customer) in data.topCustomers.indexed)
                      ListTile(
                        contentPadding: .zero,
                        leading: CircleAvatar(
                          backgroundColor: index == 0 ? AppColors.mango : null,
                          foregroundColor: index == 0 ? AppColors.onMango : null,
                          child: Text('${index + 1}', style: const TextStyle(fontWeight: .w700)),
                        ),
                        title: Text(customer.name, style: const TextStyle(fontWeight: .w600)),
                        subtitle: Text('${customer.invoiceCount} hóa đơn'),
                        trailing: Text(
                          customer.total.asMoney,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        onTap: () => context.go('/customers/${customer.id}'),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.titleColor});

  final String title;
  final Color? titleColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const .all(20),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: .w700, color: titleColor),
          ),
          child,
        ],
      ),
    ),
  );
}

class _StatusList extends StatelessWidget {
  const _StatusList({required this.items, required this.invoiceCount});

  final List<StatusStat> items;
  final int invoiceCount;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 20,
    children: [
      for (final item in items)
        Column(
          crossAxisAlignment: .start,
          spacing: 8,
          children: [
            Row(
              spacing: 8,
              children: [
                Icon(item.status.icon, size: 18, color: item.status.color),
                Expanded(child: Text(item.status.value)),
                Text('${item.count} · ${item.total.asMoney}'),
              ],
            ),
            LinearProgressIndicator(
              value: invoiceCount == 0 ? 0 : item.count / invoiceCount,
              color: item.status.color,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              minHeight: 8,
              borderRadius: .circular(4),
            ),
          ],
        ),
    ],
  );
}
