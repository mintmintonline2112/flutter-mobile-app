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

/// Các hình thức thanh toán để chọn trong form hóa đơn.
const paymentMethods = ['Tiền mặt', 'Chuyển khoản', 'Thẻ'];

/// Một dòng sản phẩm trong hóa đơn.
class InvoiceItem {
  const InvoiceItem({required this.name, required this.quantity, required this.unitPrice});

  InvoiceItem.fromJson(Json json)
    : name = json['name'] as String,
      quantity = json['quantity'] as int,
      unitPrice = (json['unitPrice'] as num).toDouble();

  final String name;
  final int quantity;
  final double unitPrice;

  double get total => quantity * unitPrice;

  Json toJson() => {'name': name, 'quantity': quantity, 'unitPrice': unitPrice};
}

/// Hạn thanh toán mặc định: 7 ngày sau ngày tạo.
DateTime defaultDueDate(DateTime created) => DateTime(created.year, created.month, created.day + 7);

class Invoice {
  const Invoice({
    this.id,
    required this.total,
    required this.payment,
    required this.status,
    required this.created,
    required this.dueDate,
    this.daysLeft,
    this.items = const [],
  });

  Invoice.fromJson(Json json)
    : id = json['id'] as int,
      total = (json['total'] as num).toDouble(),
      payment = json['payment'] as String,
      status = .parse(json['status'] as String),
      created = .parse(json['created'] as String),
      dueDate = .parse(json['dueDate'] as String),
      daysLeft = json['daysLeft'] as int?,
      items = (json['items'] as List).cast<Json>().map(InvoiceItem.fromJson).toList();

  final int? id;
  final double total;
  final String payment;
  final InvoiceStatus status;
  final DateTime created;

  /// Hạn thanh toán.
  final DateTime dueDate;

  /// Số ngày còn lại tới hạn do server tính, số âm là đã trễ; null là không phải chờ thu tiền.
  final int? daysLeft;

  /// Có sản phẩm thì server tự cộng thành tổng tiền.
  final List<InvoiceItem> items;

  Invoice withStatus(InvoiceStatus status) => Invoice(
    id: id,
    total: total,
    payment: payment,
    status: status,
    created: created,
    dueDate: dueDate,
    items: items,
  );

  Json toJson() => {
    'total': total,
    'payment': payment,
    'status': status.value,
    'created': created.asIsoDate,
    'dueDate': dueDate.asIsoDate,
    'items': [for (final item in items) item.toJson()],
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
  const InvoiceFilter({this.status, this.payment, this.total, this.created, this.overdue = false});

  final InvoiceStatus? status;
  final String? payment;
  final double? total;

  /// Khoảng ngày tạo, tính cả hai đầu.
  final DateTimeRange? created;

  /// Chỉ lấy hóa đơn quá hạn.
  final bool overdue;

  bool get isActive => toQuery().isNotEmpty;

  Map<String, String> toQuery() => {
    'status': ?status?.value,
    'payment': ?payment,
    'total': ?total?.toStringAsFixed(2),
    'from': ?created?.start.asIsoDate,
    'to': ?created?.end.asIsoDate,
    if (overdue) 'overdue': 'true',
  };
}
