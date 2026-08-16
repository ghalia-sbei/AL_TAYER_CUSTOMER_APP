class MyLocationsArgs {
  const MyLocationsArgs({this.selectForOrderStop = false});

  /// When true (opened from place-order SelectLocationView), tapping an
  /// address selects it for the order stop instead of edit/delete.
  final bool selectForOrderStop;
}
