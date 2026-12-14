import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_links_block/kokonotsu_links_block.dart';

Map<String, Object?> linkJson(Link link) {
  return {'id': link.id, 'title': link.title, 'url': link.url};
}

Map<String, Object?> linkChangeJson(LinkChange change) {
  return {'project': change.project.name, 'link': linkJson(change.link)};
}
