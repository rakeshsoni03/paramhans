import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'visitor_repository.dart';

final visitorRepositoryProvider = Provider<VisitorRepository>((ref) {
  return VisitorRepository();
});
