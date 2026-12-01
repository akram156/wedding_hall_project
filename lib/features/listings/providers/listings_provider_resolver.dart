import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/features/listings/providers/listings_provider.dart';

/// Resolves a [ListingsProvider] from [injected], then from `Provider` in [context],
/// or returns `null` if no ancestor `ListingsProvider` is registered yet.
ListingsProvider? maybeResolveListingsProvider(
  BuildContext context,
  ListingsProvider? injected,
) {
  if (injected != null) return injected;
  try {
    return Provider.of<ListingsProvider>(context, listen: false);
  } on ProviderNotFoundException {
    return null;
  }
}
