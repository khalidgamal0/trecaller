import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/access_control_service.dart';

final accessControlServiceProvider = Provider<AccessControlService>(
  (ref) => AccessControlService(),
);
