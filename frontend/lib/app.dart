import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api/api_client.dart';
import 'core/theme.dart';
import 'core/widgets/auth_scope.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/login_page.dart';
import 'features/customers/customer_repository.dart';
import 'features/customers/customers_page.dart';
import 'features/dashboard/dashboard_page.dart';
import 'features/invoices/invoice_repository.dart';
import 'features/invoices/invoices_page.dart';

class App extends StatefulWidget {
  const App({super.key, required this.api});

  final ApiClient api;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _customers = CustomerRepository(widget.api);
  late final _invoices = InvoiceRepository(widget.api);
  late final _auth = AuthRepository(widget.api);

  late final _router = GoRouter(
    refreshListenable: widget.api.session,
    redirect: (_, state) {
      final atLogin = state.matchedLocation == '/login';
      if (!widget.api.session.signedIn) return atLogin ? null : '/login';
      return atLogin ? '/' : null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) => NoTransitionPage(
          key: state.pageKey,
          child: LoginPage(repository: _auth),
        ),
      ),
      GoRoute(
        path: '/dashboard',
        pageBuilder: (_, state) => NoTransitionPage(
          key: state.pageKey,
          child: DashboardPage(api: widget.api),
        ),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (_, state) => NoTransitionPage(
          key: state.pageKey,
          child: CustomersPage(repository: _customers),
        ),
        routes: [
          GoRoute(
            path: 'customers/:id',
            redirect: (_, state) => int.tryParse(state.pathParameters['id']!) == null ? '/' : null,
            pageBuilder: (_, state) => NoTransitionPage(
              key: state.pageKey,
              child: InvoicesPage(
                key: state.pageKey,
                customerId: int.parse(state.pathParameters['id']!),
                customers: _customers,
                invoices: _invoices,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: themeMode,
    builder: (_, mode, _) => AuthScope(
      onLogout: _auth.logout,
      child: MaterialApp.router(
        title: 'Quản lý hóa đơn',
        debugShowCheckedModeBanner: false,
        locale: const Locale('vi'),
        supportedLocales: const [Locale('vi')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: buildTheme(.light),
        darkTheme: buildTheme(.dark),
        themeMode: mode,
        routerConfig: _router,
      ),
    ),
  );
}
