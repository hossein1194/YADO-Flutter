import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../data/reminder_repository.dart';
import '../models/reminder.dart';
import '../services/jalali_recurrence.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = ReminderRepository();

  late Future<List<Reminder>> _reminders;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _reminders = _repository.all();
  }

  Future<void> _addReminder() async {
    final title = TextEditingController();

    var repeat = ReminderRepeat.once;
    var date = DateTime.now().add(const Duration(hours: 1));

    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('یادآور جدید'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'عنوان یادآور',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReminderRepeat>(
                    initialValue: repeat,
                    decoration: const InputDecoration(
                      labelText: 'تکرار',
                    ),
                    items: ReminderRepeat.values.map((r) {
                      return DropdownMenuItem(
                        value: r,
                        child: Text(_repeatLabel(r)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        repeat = value ?? ReminderRepeat.once;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selected = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 1),
                        ),
                        lastDate: DateTime.now().add(
                          const Duration(days: 3650),
                        ),
                      );

                      if (selected != null) {
                        setDialogState(() {
                          date = DateTime(
                            selected.year,
                            selected.month,
                            selected.day,
                            date.hour,
                            date.minute,
                          );
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_month),
                    label: Text('تاریخ انتخابی: ${_jalali(date)}'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final selected = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(date),
                      );

                      if (selected != null) {
                        setDialogState(() {
                          date = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            selected.hour,
                            selected.minute,
                          );
                        });
                      }
                    },
                    icon: const Icon(Icons.access_time),
                    label: Text(
                      'ساعت: ${date.hour.toString().padLeft(2, '0')}:'
                      '${date.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: const Text('انصراف'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  child: const Text('ذخیره'),
                ),
              ],
            );
          },
        );
      },
    );

    if (accepted == true && title.text.trim().isNotEmpty) {
      await _repository.insert(
        Reminder(
          id: null,
          title: title.text.trim(),
          firstOccurrence: date,
          repeat: repeat,
        ),
      );

      if (mounted) {
        setState(_reload);
      }
    }

    title.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('یادو'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addReminder,
        icon: const Icon(Icons.add),
        label: const Text('یادآور'),
      ),
      body: FutureBuilder<List<Reminder>>(
        future: _reminders,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'خطا در خواندن یادآورها: ${snapshot.error}',
              ),
            );
          }

          final items = snapshot.data ?? const <Reminder>[];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                _jalali(DateTime.now()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text('هنوز یادآوری ثبت نشده است.'),
                  ),
                ),
              ...items.map((item) {
                final next = JalaliRecurrence.nextOccurrence(item);

                return Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.notifications_active,
                      color: item.isEnabled
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey,
                    ),
                    title: Text(item.title),
                    subtitle: Text(
                      '${_repeatLabel(item.repeat)} • '
                      '${next == null ? 'بدون نوبت آینده' : _jalali(next)}'
                      '${next == null ? '' : ' ${next.hour.toString().padLeft(2, '0')}:${next.minute.toString().padLeft(2, '0')}'}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'toggle') {
                          await _repository.setEnabled(
                            item.id!,
                            !item.isEnabled,
                          );
                        } else if (value == 'delete') {
                          await _repository.delete(item.id!);
                        }

                        if (mounted) {
                          setState(_reload);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(
                            item.isEnabled
                                ? 'غیرفعال‌کردن'
                                : 'فعال‌کردن',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('حذف'),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  static String _jalali(DateTime date) {
    final j = Jalali.fromDateTime(date);

    return '${j.year}/'
        '${j.month.toString().padLeft(2, '0')}/'
        '${j.day.toString().padLeft(2, '0')}';
  }

  static String _repeatLabel(ReminderRepeat repeat) {
    return switch (repeat) {
      ReminderRepeat.once => 'یک‌بار',
      ReminderRepeat.daily => 'روزانه',
      ReminderRepeat.weekly => 'هفتگی',
      ReminderRepeat.monthly => 'ماهانه',
      ReminderRepeat.yearly => 'سالانه',
    };
  }
}
