import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/core/api/api_client.dart';
import 'package:frontend/core/theme.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Điện thoại hiện thẻ, xoay ngang vẫn giữ nội dung tìm kiếm', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final client = MockClient(
      (request) async => http.Response.bytes(
        utf8.encode(
          jsonEncode([
            {'id': 1, 'name': 'Nguyễn An', 'address': 'Huế', 'phone': '0901234567'},
          ]),
        ),
        200,
      ),
    );

    await tester.pumpWidget(App(api: ApiClient(client: client)));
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
        body = [
          {'id': 7, 'total': 1500.0, 'payment': 'Thẻ', 'status': 'Paid', 'created': '2026-12-01'},
        ];
      } else if (path.endsWith('/customers/1')) {
        body = {'id': 1, 'name': 'Nguyễn An', 'address': 'Huế', 'phone': null};
      } else {
        body = [
          {'id': 1, 'name': 'Nguyễn An', 'address': 'Huế', 'phone': null},
        ];
      }
      return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
    });

    await tester.pumpWidget(App(api: ApiClient(client: client)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nguyễn An'));
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);
    expect(find.textContaining('01/12/2026'), findsOneWidget);

    await tester.tap(find.text('Thêm hóa đơn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập số tiền hợp lệ'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Tổng tiền').last, '250000');
    await tester.enterText(find.widgetWithText(TextFormField, 'Hình thức thanh toán'), 'Tiền mặt');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final post = requests.singleWhere((r) => r.method == 'POST');
    expect(post.url.path, '/api/customers/1/invoices');
    expect(jsonDecode(post.body), containsPair('total', 250000));

    await tester.tap(find.byTooltip('Đổi trạng thái'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Canceled').last);
    await tester.pumpAndSettle();
    final put = requests.singleWhere((r) => r.method == 'PUT');
    expect(put.url.path, '/api/customers/1/invoices/7');
    expect(jsonDecode(put.body), containsPair('status', 'Canceled'));

    await tester.tap(find.text('Tìm theo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thanh toán').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'thẻ');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(requests.any((r) => r.url.queryParameters['payment'] == 'thẻ'), isTrue);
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
              }
            : <Object>[];
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      });
      await tester.pumpWidget(
        App(
          key: UniqueKey(),
          api: ApiClient(client: client),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tổng quan'));
      await tester.pumpAndSettle();
      expect(find.text('T12'), findsOneWidget);
      expect(find.text('Nguyễn An'), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Chế độ tối'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Chế độ sáng'), findsOneWidget);

    // Mở lại app vẫn nhớ chế độ đã chọn
    themeMode.value = .system;
    await loadThemeMode();
    expect(themeMode.value, ThemeMode.dark);
  });
}
