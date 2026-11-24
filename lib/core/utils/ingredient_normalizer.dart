/// Normalizes an ingredient name so "Tomatoes", "tomato " and "TOMATO" all
/// group together: lowercase, trimmed, collapsed spaces, and simple plurals
/// turned singular.
String normalizeIngredientName(String raw) {
  var s = raw.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  if (s.isEmpty) return s;

  // Singularize a few common plural endings (heuristic, good enough).
  if (s.endsWith('ies') && s.length > 4) {
    s = '${s.substring(0, s.length - 3)}y'; // berries -> berry
  } else if (s.endsWith('oes') && s.length > 4) {
    s = s.substring(0, s.length - 2); // tomatoes -> tomato
  } else if (s.endsWith('ses') && s.length > 4) {
    s = s.substring(0, s.length - 2); // glasses -> glass
  } else if (s.endsWith('s') && !s.endsWith('ss') && s.length > 3) {
    s = s.substring(0, s.length - 1); // onions -> onion
  }
  return s;
}
