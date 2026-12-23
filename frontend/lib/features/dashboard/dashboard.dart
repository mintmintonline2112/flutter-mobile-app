import '../../core/api/api_client.dart';
import '../invoices/invoice.dart';

typedef StatusStat = ({InvoiceStatus status, int count, double total});
typedef MonthStat = ({DateTime month, double revenue});
typedef TopCustomer = ({int id, String name, int invoiceCount, double total});

class Dashboard {
  Dashboard.fromJson(Json json)
    : customerCount = json['customerCount'] as int,
      invoiceCount = json['invoiceCount'] as int,
      revenue = _money(json['revenue']),
      pending = _money(json['pending']),
      byStatus = [
        for (final item in (json['byStatus'] as List).cast<Json>())
          (
            status: .parse(item['status'] as String),
            count: item['count'] as int,
            total: _money(item['total']),
          ),
      ],
      byMonth = [
        for (final item in (json['byMonth'] as List).cast<Json>())
          (month: .parse('${item['month']}-01'), revenue: _money(item['revenue'])),
      ],
      topCustomers = [
        for (final item in (json['topCustomers'] as List).cast<Json>())
          (
            id: item['id'] as int,
            name: item['name'] as String,
            invoiceCount: item['invoiceCount'] as int,
            total: _money(item['total']),
          ),
      ];

  final int customerCount;
  final int invoiceCount;
  final double revenue;
  final double pending;
  final List<StatusStat> byStatus;
  final List<MonthStat> byMonth;
  final List<TopCustomer> topCustomers;

  static double _money(Object? value) => (value as num).toDouble();
}
