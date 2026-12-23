import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/utils/formatters.dart';

enum InvoiceStatus {
  sent('Sent', Colors.blue, Icons.send),
  paid('Paid', Colors.green, Icons.check_circle),
  canceled('Canceled', Colors.red, Icons.cancel);

  const InvoiceStatus(this.value, this.color, this.icon);

  /// Giá trị dùng trong API và database.
  final String value;
  final MaterialColor color;
  final IconData icon;

  static InvoiceStatus parse(String value) => values.firstWhere((s) => s.value == value);
}

class Invoice {
  const Invoice({
    this.id,
    required this.total,
    required this.payment,
    required this.status,
    required this.created,
  });

  Invoice.fromJson(Json json)
    : id = json['id'] as int,
      total = (json['total'] as num).toDouble(),
      payment = json['payment'] as String,
      status = .parse(json['status'] as String),
      created = .parse(json['created'] as String);

  final int? id;
  final double total;
  final String payment;
  final InvoiceStatus status;
  final DateTime created;

  Invoice withStatus(InvoiceStatus status) =>
      Invoice(id: id, total: total, payment: payment, status: status, created: created);

  Json toJson() => {
    'total': total,
    'payment': payment,
    'status': status.value,
    'created': created.asIsoDate,
  };
}

class InvoiceSummary {
  InvoiceSummary.fromJson(Json json)
    : count = json['count'] as int,
      total = (json['total'] as num).toDouble();

  final int count;
  final double total;
}

/// Điều kiện tìm kiếm; điều kiện nào null thì không gửi lên server.
class InvoiceFilter {
  const InvoiceFilter({this.status, this.payment, this.total});

  final InvoiceStatus? status;
  final String? payment;
  final double? total;

  Map<String, String> toQuery() => {
    'status': ?status?.value,
    'payment': ?payment,
    'total': ?total?.toStringAsFixed(2),
  };
}
