/// Nombre de caractères au plus dans la description d'un projet.
const maxProjectDescriptionLength = 2000;

/// Message d'erreur si [description] est trop longue, sinon `null`.
String? findProjectDescriptionError(String description) {
  if (description.length > maxProjectDescriptionLength) {
    return 'Description must be at most $maxProjectDescriptionLength '
        'characters.';
  }
  return null;
}
