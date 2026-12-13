/// Compare deux suites d'octets en temps constant, pour ne rien révéler par la durée.
bool constantTimeEquals(List<int> first, List<int> second) {
  if (first.length != second.length) {
    return false;
  }
  var difference = 0;
  for (var index = 0; index < first.length; index++) {
    difference |= first[index] ^ second[index];
  }
  return difference == 0;
}
