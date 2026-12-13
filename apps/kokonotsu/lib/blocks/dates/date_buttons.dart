import 'package:kokonotsu_core/kokonotsu_core.dart';
import 'package:material_ui/material_ui.dart';

const _yearsBefore = 1;
const _yearsAfter = 5;

/// Boutons pour choisir une date dans un calendrier ou l'enlever.
class DateButtons extends StatelessWidget {
  const DateButtons({
    super.key,
    required this.date,
    required this.today,
    required this.pickTooltip,
    required this.removeTooltip,
    required this.onDateChanged,
  });

  final DueDate? date;
  final DueDate today;
  final String pickTooltip;
  final String removeTooltip;
  final void Function(DueDate? date) onDateChanged;

  @override
  Widget build(BuildContext context) {
    void pickDate() {
      _pickDate(context);
    }

    void removeDate() {
      onDateChanged(null);
    }

    final buttons = <Widget>[
      IconButton(
        icon: const Icon(Icons.event_outlined),
        tooltip: pickTooltip,
        onPressed: pickDate,
      ),
    ];
    if (date != null) {
      buttons.add(
        IconButton(
          icon: const Icon(Icons.event_busy_outlined),
          tooltip: removeTooltip,
          onPressed: removeDate,
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: buttons);
  }

  Future<void> _pickDate(BuildContext context) async {
    var initialDate = DateTime(today.year, today.month, today.day);
    final currentDate = date;
    if (currentDate != null) {
      initialDate = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day,
      );
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(today.year - _yearsBefore),
      lastDate: DateTime(today.year + _yearsAfter),
    );
    if (picked == null) {
      return;
    }
    onDateChanged(DueDate.fromDateTime(picked));
  }
}
