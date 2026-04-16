import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'visitor_repository.dart';

final visitorRepositoryProvider = Provider<VisitorRepository>((ref) {
  final repo = VisitorRepository();
  ref.onDispose(() {
    repo.closeDb();
  });
  return repo;
});
