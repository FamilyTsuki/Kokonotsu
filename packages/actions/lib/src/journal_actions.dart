import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_journal_block/kokonotsu_journal_block.dart';

import 'journal_block_lookup.dart';
import 'project_actions.dart';
import 'project_details.dart';
import 'project_lookup.dart';

/// Écriture dans le journal d'un projet.
extension JournalActions on ProjectActions {
  /// Écrit une note datée de maintenant, en créant le bloc journal si le
  /// projet n'en a pas.
  Future<JournalEntryChange> addJournalEntry(
    String projectReference,
    String title, {
    String text = '',
  }) async {
    final project = await findProject(apiClient, projectReference);
    final journalBlock = await _findOrAddJournalBlock(project);

    final updatedJournal = Journal.fromData(journalBlock.data)
        .withNewEntry(title: title, text: text, writtenAt: DateTime.now());
    await apiClient.updateBlockData(journalBlock.id, updatedJournal.toData());
    return JournalEntryChange(
      project: project,
      entry: updatedJournal.entries.last,
    );
  }

  Future<Block> _findOrAddJournalBlock(Project project) async {
    final blocks = await apiClient.listBlocks(project.id);
    final existingBlock = findJournalBlock(blocks);
    if (existingBlock != null) {
      return existingBlock;
    }
    return apiClient.addBlock(project.id, const JournalBlockType().id);
  }
}
