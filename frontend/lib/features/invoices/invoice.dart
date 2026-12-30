import 'package:material_ui/material_ui.dart';

import '../../core/api/api_client.dart';
import '../../core/utils/formatters.dart';

enum InvoiceStatus {
  sent('Sent', Color(0xFFEBA012), Color(0xFF7A4A00), Color(0xFFFFD88F), Icons.send),
  paid('Paid', Color(0xFF14966F), Color(0xFF07503E), Color(0xFF9BE8CC), Icons.check_circle),
  canceled('Canceled', Color(0xFFDC5166), Color(0xFF951F35), Color(0xFFFFB8C3), Icons.cancel);

  const InvoiceStatus(this.value, this.color, this._darkText, this._lightText, this.icon);

  /// Giá trị dùng trong API và database.
  final String value;
  final Color color;
  final Color _darkText;
  final Color _lightText;
  final IconData icon;

  /// Màu chữ đọc rõ trên nền nhạt của trạng thái, theo chế độ sáng/tối.
  Color textColor(Brightness brightness) => brightness == .dark ? _lightText : _darkText;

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
