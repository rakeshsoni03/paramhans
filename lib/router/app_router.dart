import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/detail/visitor_detail_screen.dart';
import '../features/home/home_screen.dart';
import '../features/register/register_screen.dart';
import '../features/report/report_screen.dart';
import '../features/settings/data_backup_screen.dart';
import '../features/search/search_screen.dart';
import '../features/visit/visit_entry_screen.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/visitor/:id',
        name: 'visitor',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          return VisitorDetailScreen(visitorId: id);
        },
        routes: [
          GoRoute(
            path: 'visit',
            name: 'visitorVisit',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);
              return VisitEntryScreen(visitorId: id);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) {
          final q = state.uri.queryParameters['q'];
          return RegisterScreen(initialQuery: q);
        },
      ),
      GoRoute(
        path: '/report',
        name: 'report',
        builder: (context, state) => const ReportScreen(),
      ),
      GoRoute(
        path: '/settings/backup',
        name: 'backup',
        builder: (context, state) => const DataBackupScreen(),
      ),
    ],
  );
});
