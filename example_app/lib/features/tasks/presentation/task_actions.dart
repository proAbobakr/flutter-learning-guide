import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';

/// Runs a write and reports a failure in a SnackBar. Returns true on success.
Future<bool> runTaskAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  }
}
