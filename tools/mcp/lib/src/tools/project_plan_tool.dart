import 'package:dart_mcp/server.dart';
import 'package:kokonotsu_actions/kokonotsu_actions.dart';
import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:kokonotsu_milestones_block/kokonotsu_milestones_block.dart';
import 'package:kokonotsu_tasks_block/kokonotsu_tasks_block.dart';

import '../blocks/milestones/milestone_json.dart';
import '../blocks/tasks/task_json.dart';
import 'kokonotsu_tool.dart';

const _name = 'name';
const _description = 'description';
const _tasks = 'tasks';
const _milestones = 'milestones';
const _notes = 'notes';
const _confirmed = 'confirmed';
const _title = 'title';
const _text = 'text';
const _kind = 'kind';
const _due = 'due';
const _target = 'target';

Schema _entries(String date) {
  return Schema.list(
    items: Schema.object(
      properties: {
        _title: Schema.string(),
        date: Schema.string(description: 'Date facultative AAAA-MM-JJ.'),
      },
      required: [_title],
      additionalProperties: false,
    ),
  );
}

KokonotsuTool buildProjectPlanTool(ProjectActions actions) {
  return KokonotsuTool(
    definition: Tool(
      name: 'create_project_plan',
      description: 'Préparer un projet avec tâches, étapes et notes. Présenter le plan sans écrire puis attendre l’accord explicite avant de rappeler avec confirmed=true.',
      inputSchema: Schema.object(
        properties: {
          _name: Schema.string(description: 'Nom du nouveau projet.'),
          _description: Schema.string(
            description:
                'Description facultative : ce qu’est le projet, son but.',
          ),
          _tasks: _entries(_due),
          _milestones: _entries(_target),
          _notes: Schema.list(
            items: Schema.object(
              properties: {
                _text: Schema.string(),
                _kind: Schema.string(
                  description: 'note, idea ou task. Par défaut note.',
                ),
              },
              required: [_text],
              additionalProperties: false,
            ),
          ),
          _confirmed: Schema.bool(
            description: 'Par défaut false pour un aperçu sans écriture.',
          ),
        },
        required: [_name],
        additionalProperties: false,
      ),
    ),
    action: (arguments) async {
      final plan = _readPlan(arguments);
      final confirmed = arguments.readFlag(_confirmed);
      return {
        if (confirmed) 'id': await actions.createProjectPlan(plan),
        'created': confirmed,
        _name: plan.name,
        _description: plan.description,
        _tasks: [
          for (final task in plan.tasks.tasks)
            if (confirmed)
              taskJson(task)
            else
              {
                _title: task.title,
                if (task.due != null) _due: task.due!.toIso(),
              },
        ],
        _milestones: [
          for (final item in plan.milestones.milestones)
            if (confirmed)
              milestoneJson(item)
            else
              {
                _title: item.title,
                if (item.target != null) _target: item.target!.toIso(),
              },
        ],
        _notes: [
          for (final note in plan.notes)
            {_text: note.text, _kind: note.kind.name},
        ],
      };
    },
  );
}

String _requiredText(ToolArguments args, String key) {
  final text = args.readString(key).trim();
  if (text.isEmpty) {
    throw ToolArgumentException('Le champ "$key" est vide.');
  }
  return text;
}

PlannedNote _readNote(ToolArguments args) {
  args.checkKeys({_text, _kind});
  final kind = args.readOptionalString(_kind) ?? NoteKind.note.name;
  final value = NoteKind.values.asNameMap()[kind];
  if (value == null) {
    throw const ToolArgumentException('Type attendu : note, idea ou task.');
  }
  return (text: _requiredText(args, _text), kind: value);
}

ProjectPlan _readPlan(ToolArguments args) {
  args.checkKeys({
    _name,
    _description,
    _tasks,
    _milestones,
    _notes,
    _confirmed,
  });
  final name = _requiredText(args, _name);
  var tasks = const TaskList([]);
  for (final entry in args.readObjects(_tasks)) {
    entry.checkKeys({_title, _due});
    tasks = tasks.withNewTask(
      _requiredText(entry, _title),
      due: entry.readOptionalDueDate(_due),
    );
  }
  var milestones = const MilestoneList([]);
  for (final entry in args.readObjects(_milestones)) {
    entry.checkKeys({_title, _target});
    milestones = milestones.withNewMilestone(
      _requiredText(entry, _title),
      target: entry.readOptionalDueDate(_target),
    );
  }
  final notes = [
    for (final entry in args.readObjects(_notes)) _readNote(entry),
  ];
  if (tasks.tasks.isEmpty && milestones.milestones.isEmpty && notes.isEmpty) {
    throw const ToolArgumentException(
      'Ajouter au moins une tâche, une étape ou une note.',
    );
  }
  return ProjectPlan(
    name: name,
    description: args.readOptionalString(_description) ?? '',
    tasks: tasks,
    milestones: milestones,
    notes: notes,
  );
}
