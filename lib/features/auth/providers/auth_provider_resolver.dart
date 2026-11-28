import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/features/auth/providers/auth_provider.dart';

/// Resolves an [AuthProvider] from [injected], then from `Provider` in [context],
/// or returns `null` if no ancestor `AuthProvider` is registered yet.
AuthProvider? maybeResolveAuthProvider(
  BuildContext context,
  AuthProvider? injected,
) {
  if (injected != null) return injected;
  try {
    return Provider.of<AuthProvider>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}
