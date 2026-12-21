import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

/// Écrit les liens dans [output], un par ligne avec son id et son adresse.
void writeLinks(StringSink output, List<Link> links) {
  if (links.isEmpty) {
    return;
  }
  output.writeln('Liens :');
  for (final link in links) {
    output.writeln('${link.id}  ${link.title}  ${link.url}');
  }
}
