const _doneMark = '[x]';
const _todoMark = '[ ]';

/// Case cochée si [finished], vide sinon.
String checkMark(bool finished) {
  if (finished) {
    return _doneMark;
  }
  return _todoMark;
}
