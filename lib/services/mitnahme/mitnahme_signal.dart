// Told by the stores of saved things whenever something changed. Kept apart
// from the service, so that the stores do not have to know it.

class MitnahmeSignal {
  MitnahmeSignal._();

  static void Function()? hoerer;

  static void melde() => hoerer?.call();
}
