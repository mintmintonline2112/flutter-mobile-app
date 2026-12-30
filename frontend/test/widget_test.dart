import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/core/api/api_client.dart';
import 'package:frontend/core/api/session.dart';
import 'package:frontend/core/theme.dart';
import 'package:frontend/core/utils/formatters.dart';
import 'package:frontend/features/invoices/due_badge.dart';
import 'package:frontend/features/invoices/invoice.dart';
import 'package:frontend/features/invoices/invoice_form.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Json _page(List<Json> items, {int page = 0, int size = 20, int? total}) => {
  'items': items,
  'page': page,
  'size': size,
  'total': total ?? items.length,
};

http.Response _reply(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Điện thoại hiện thẻ, xoay ngang vẫn giữ nội dung tìm kiếm', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final client = MockClient(
      (request) async => http.Response.bytes(
        utf8.encode(
          jsonEncode(
            _page([
              {'id': 1, 'name': 'Nguyễn An', 'address': 'Huế', 'phone': '0901234567'},
            ]),
          ),
        ),
        200,
      ),
    );

    await tester.pumpWidget(
      App(
        api: ApiClient(
          client: client,
          session: Session(token: 'token'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsNothing);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byTooltip('Sửa').hitTestable(), findsOneWidget);
    expect(find.byTooltip('Xóa').hitTestable(), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'an');
    await tester.pumpAndSettle(const Duration(milliseconds: 350));
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('an'), findsOneWidget);
  });

  testWidgets('Chọn khách hàng, xem tổng, thêm và tìm hóa đơn', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 900);
    addTearDown(tester.view.reset);
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      final Object body;
      if (request.method == 'POST') {
        body = {'id': 9};
      } else if (path.endsWith('/summary')) {
        body = {'count': 2, 'total': 1500};
      } else if (path.endsWith('/invoices')) {
        body = {
          'page': _page([
            {
              'id': 7,
              'total': 1500.0,
              'payment': 'Thẻ',
              'status': 'Sent',
              'created': '2026-12-01',
              'dueDate': '2026-12-08',
              'daysLeft': -40,
              'items': [
                {'name': 'Áo thun', 'quantity': 3, 'unitPrice': 500},
              ],
            },
          ]),
          'amount': 1500,
        };
      } else if (path.endsWith('/customers/1')) {
        body = {'id': 1, 'name': 'Nguyễn An', 'address': 'Huế', 'phone': null};
      } else {
        body = _page([
          {'id': 1, 'name': 'Nguyễn An', 'address': 'Huế', 'phone': null},
        ]);
      }
      return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
    });

    await tester.pumpWidget(
      App(
        api: ApiClient(
          client: client,
          session: Session(token: 'token'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nguyễn An'));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('01/12/2026'), findsOneWidget);
    expect(find.text('Quá hạn 40 ngày'), findsOneWidget);
    expect(requests.last.headers['Authorization'], 'Bearer token');

    // Bấm vào hóa đơn để xem sản phẩm
    await tester.tap(find.text('#7'));
    await tester.pumpAndSettle();
    expect(find.text('Áo thun'), findsOneWidget);
    expect(find.text('3 × 500 ₫'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thêm hóa đơn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập số tiền hợp lệ'), findsOneWidget);
    expect(find.text('Vui lòng chọn hình thức thanh toán'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Tổng tiền').last, '250000');
    await tester.tap(find.text('Hình thức thanh toán'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chuyển khoản').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final post = requests.singleWhere((r) => r.method == 'POST');
    expect(post.url.path, '/api/customers/1/invoices');
    expect(jsonDecode(post.body), containsPair('total', 250000));
    expect(jsonDecode(post.body), containsPair('payment', 'Chuyển khoản'));
    expect(
      jsonDecode(post.body),
      containsPair('dueDate', defaultDueDate(DateTime.now()).asIsoDate),
    );

    await tester.tap(find.byTooltip('Đổi trạng thái'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canceled').last);
    await tester.pumpAndSettle();
    final put = requests.singleWhere((r) => r.method == 'PUT');
    expect(put.url.path, '/api/customers/1/invoices/7');
    expect(jsonDecode(put.body), containsPair('status', 'Canceled'));
    // Đổi trạng thái không được làm mất hạn thanh toán và sản phẩm
    expect(jsonDecode(put.body), containsPair('dueDate', '2026-12-08'));
    expect((jsonDecode(put.body) as Json)['items'], [
      {'name': 'Áo thun', 'quantity': 3, 'unitPrice': 500.0},
    ]);

    // Nhập sản phẩm thì tổng tiền tự cộng
    requests.clear();
    await tester.tap(find.text('Thêm hóa đơn'));
    await tester.pumpAndSettle();
    for (final (name, quantity, price) in [('Mũ', '2', '100.000'), ('Tất', '3', '20000')]) {
      await tester.tap(find.text('Thêm sản phẩm'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Tên sản phẩm').last, name);
      await tester.enterText(find.widgetWithText(TextFormField, 'Số lượng').last, quantity);
      await tester.enterText(find.widgetWithText(TextFormField, 'Đơn giá').last, price);
      await tester.pumpAndSettle();
    }
    expect(find.text('260.000 ₫'), findsOneWidget);
    await tester.tap(find.byTooltip('Bỏ sản phẩm').first);
    await tester.pumpAndSettle();
    expect(find.text('Tất'), findsOneWidget);
    await tester.tap(find.text('Hình thức thanh toán'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thẻ').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final withItems = jsonDecode(requests.singleWhere((r) => r.method == 'POST').body) as Json;
    expect(withItems['total'], 60000);
    expect(withItems['items'], [
      {'name': 'Tất', 'quantity': 3, 'unitPrice': 20000.0},
    ]);

    // Lọc nhiều điều kiện cùng lúc
    Future<void> choose(String field, String option) async {
      await tester.tap(find.ancestor(of: find.text(field), matching: find.byType(InputDecorator)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await tester.tap(find.widgetWithText(ChoiceChip, 'Paid'));
    await choose('Thời gian', 'Tháng trước');
    await choose('Thanh toán', 'Thẻ');
    await tester.enterText(find.widgetWithText(TextField, 'Số tiền'), '3.600.000');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    expect(requests.lastWhere((r) => r.url.path.endsWith('/invoices')).url.queryParameters, {
      'status': 'Paid',
      'payment': 'Thẻ',
      'total': '3600000.00',
      'from': DateTime(now.year, now.month - 1).asIsoDate,
      'to': DateTime(now.year, now.month, 0).asIsoDate,
      'page': '0',
    });
    expect(find.textContaining('Tìm thấy 1 hóa đơn'), findsOneWidget);

    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(requests.lastWhere((r) => r.url.path.endsWith('/invoices')).url.queryParameters, {
      'page': '0',
    });
    expect(find.textContaining('Tìm thấy'), findsNothing);
    expect(find.text('Mọi lúc'), findsOneWidget);
  });

  testWidgets('Tổng quan hiện số liệu, đổi được chế độ tối', (tester) async {
    addTearDown(() => themeMode.value = .system);
    for (final size in const [Size(390, 844), Size(1200, 800)]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final client = MockClient((request) async {
        final Object body = request.url.path.endsWith('/dashboard')
            ? {
                'customerCount': 3,
                'invoiceCount': 4,
                'revenue': 2480000,
                'pending': 2750000,
                'byStatus': [
                  {'status': 'Sent', 'count': 1, 'total': 2750000},
                  {'status': 'Paid', 'count': 2, 'total': 2480000},
                  {'status': 'Canceled', 'count': 0, 'total': 0},
                ],
                'byMonth': [
                  for (var m = 7; m <= 12; m++)
                    {'month': '2026-${'$m'.padLeft(2, '0')}', 'revenue': m * 1000000},
                ],
                'topCustomers': [
                  {'id': 1, 'name': 'Nguyễn An', 'invoiceCount': 2, 'total': 4250000},
                ],
                'overdue': {
                  'count': 1,
                  'total': 2750000,
                  'longest': [
                    {
                      'id': 5,
                      'customerId': 2,
                      'customerName': 'Trần Bình',
                      'total': 2750000,
                      'days': 12,
                    },
                  ],
                },
              }
            : _page([]);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      });
      await tester.pumpWidget(
        App(
          key: UniqueKey(),
          api: ApiClient(
            client: client,
            session: Session(token: 'token'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tổng quan'));
      await tester.pumpAndSettle();
      expect(find.text('T12'), findsOneWidget);
      expect(find.text('Nguyễn An'), findsOneWidget);
      expect(find.text('Quá hạn 12 ngày'), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Chế độ tối'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Chế độ sáng'), findsOneWidget);

    // Mở lại app vẫn nhớ chế độ đã chọn
    themeMode.value = .system;
    await loadThemeMode();
    expect(themeMode.value, ThemeMode.dark);
  });

  testWidgets('Tạo tài khoản, đăng xuất, đăng nhập, hết phiên', (tester) async {
    var hasAccount = false;
    var expired = false;
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/status')) return _reply({'needsSetup': !hasAccount});
      if (path.endsWith('/auth/logout')) return http.Response('', 204);
      if (request.method == 'POST') {
        final password = (jsonDecode(request.body) as Json)['password'];
        if (password != 'mat-khau-dai') return _reply({'message': 'Sai mật khẩu'}, 401);
        hasAccount = true;
        return _reply({'token': 'moi', 'username': 'chu'});
      }
      if (expired || request.headers['Authorization'] != 'Bearer moi') {
        return _reply({'message': 'Bạn cần đăng nhập'}, 401);
      }
      return _reply(_page([]));
    });
    final session = Session();
    await tester.pumpWidget(
      App(
        api: ApiClient(client: client, session: session),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> fill(String label, String text) =>
        tester.enterText(find.widgetWithText(TextFormField, label), text);
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await fill('Tên đăng nhập', 'chu');
    await fill('Mật khẩu', 'mat-khau-dai');
    await fill('Nhập lại mật khẩu', 'khac');
    await tap(find.text('Tạo tài khoản'));
    expect(find.text('Mật khẩu nhập lại không khớp'), findsOneWidget);
    await fill('Nhập lại mật khẩu', 'mat-khau-dai');
    await tap(find.text('Tạo tài khoản'));
    expect(find.text('Không có khách hàng nào'), findsOneWidget);

    // Mở lại app vẫn còn đăng nhập
    final reopened = Session();
    await reopened.load();
    expect(reopened.token, 'moi');

    await tap(find.byTooltip('Đăng xuất'));
    await fill('Tên đăng nhập', 'chu');
    await fill('Mật khẩu', 'sai');
    await tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    expect(find.text('Sai mật khẩu'), findsOneWidget);
    await fill('Mật khẩu', 'mat-khau-dai');
    await tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    expect(find.text('Không có khách hàng nào'), findsOneWidget);

    expired = true;
    await tap(find.text('Tổng quan'));
    expect(find.widgetWithText(FilledButton, 'Đăng nhập'), findsOneWidget);
    expect(session.signedIn, isFalse);
  });

  testWidgets('Chuyển trang, tìm kiếm thì về trang đầu', (tester) async {
    final queries = <Map<String, String>>[];
    final client = MockClient((request) async {
      final query = request.url.queryParameters;
      queries.add(query);
      final page = int.parse(query['page']!);
      return _reply(
        _page(
          [
            {'id': page, 'name': 'Khách trang $page', 'address': '', 'phone': ''},
          ],
          page: page,
          size: 1,
          total: 2,
        ),
      );
    });
    await tester.pumpWidget(
      App(
        api: ApiClient(
          client: client,
          session: Session(token: 'token'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Trang sau'));
    await tester.pumpAndSettle();
    expect(find.text('Khách trang 1'), findsOneWidget);
    expect(find.text('2–2 trong 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'an');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(queries.last, {'name': 'an', 'page': '0'});
  });

  testWidgets('Hạn thanh toán dời theo ngày tạo, hạn tự chọn thì giữ', (tester) async {
    Invoice? saved;
    Future<void> open(DateTime dueDate) => tester.pumpWidget(
      MaterialApp(
        home: InvoiceForm(
          key: UniqueKey(),
          onSave: (invoice) async => saved = invoice,
          invoice: Invoice(
            id: 1,
            total: 100,
            payment: 'Thẻ',
            status: .sent,
            created: DateTime(2026, 3, 10),
            dueDate: dueDate,
          ),
        ),
      ),
    );
    Future<void> pick(String field, String day) async {
      final input = find.widgetWithText(TextFormField, field);
      await tester.ensureVisible(input);
      await tester.tap(input);
      await tester.pumpAndSettle();
      await tester.tap(find.text(day));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    await open(DateTime(2026, 3, 17));
    await pick('Ngày tạo', '5');
    expect(find.text('12/03/2026'), findsOneWidget);

    await open(DateTime(2026, 3, 12));
    await pick('Ngày tạo', '15');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Hạn thanh toán không được trước ngày tạo'), findsOneWidget);
    expect(saved, isNull);
    await pick('Hạn thanh toán', '20');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(saved?.dueDate, DateTime(2026, 3, 20));
  });

  testWidgets('Nhãn hạn thanh toán', (tester) async {
    for (final (days, text) in [
      (4, null),
      (3, 'Còn 3 ngày'),
      (0, 'Đến hạn hôm nay'),
      (-1, 'Quá hạn 1 ngày'),
    ]) {
      await tester.pumpWidget(MaterialApp(home: DueBadge(days)));
      expect(find.byType(Text), text == null ? findsNothing : findsOneWidget);
      if (text != null) expect(find.text(text), findsOneWidget);
    }
  });
}
