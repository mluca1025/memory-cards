import 'package:flutter/material.dart';
import '../utils/notification_service.dart';
import '../utils/storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  String _message = NotificationService.defaultMessage;
  String _lastEntryText = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final service = NotificationService.instance;
    final enabled = await service.isReminderEnabled();
    final time = await service.getReminderTime();
    final message = await service.getMessage();
    final entries = await loadEntries();

    // How many days ago was the most recent entry?
    String lastEntry;
    if (entries.isEmpty) {
      lastEntry = 'No memories yet.';
    } else {
      final latest =
      entries.map((e) => e.date).reduce((a, b) => a.isAfter(b) ? a : b);
      final today = DateTime.now();
      final days = DateTime(today.year, today.month, today.day)
          .difference(DateTime(latest.year, latest.month, latest.day))
          .inDays;
      if (days <= 0) {
        lastEntry = 'Last memory was written today.';
      } else if (days == 1) {
        lastEntry = 'Last memory was written yesterday.';
      } else {
        lastEntry = 'Last memory was written $days days ago.';
      }
    }

    if (!mounted) return;
    setState(() {
      _reminderEnabled = enabled;
      _reminderTime = TimeOfDay(hour: time.hour, minute: time.minute);
      _message = message;
      _lastEntryText = lastEntry;
    });
  }

  Future<void> _toggleReminder(bool enabled) async {
    final service = NotificationService.instance;
    if (enabled) {
      // Android 13+ asks the user to allow notifications
      final allowed = await service.requestPermission();
      if (!allowed) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please allow notifications for this app.'),
          ),
        );
        return; // keep the switch off
      }
      await service.scheduleReminder(_reminderTime.hour, _reminderTime.minute);
    } else {
      await service.cancelReminder();
    }
    if (!mounted) return;
    setState(() => _reminderEnabled = enabled);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null) return;

    await NotificationService.instance
        .scheduleReminder(picked.hour, picked.minute);
    if (!mounted) return;
    setState(() => _reminderTime = picked);
  }

  Future<void> _editMessage() async {
    final controller = TextEditingController(text: _message);

    final newMessage = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reminder message'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          decoration: const InputDecoration(
            hintText: NotificationService.defaultMessage,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newMessage == null) return;
    final text =
    newMessage.isEmpty ? NotificationService.defaultMessage : newMessage;

    final service = NotificationService.instance;
    await service.saveMessage(text);
    // Reschedule so the new text is used by the daily notification
    if (_reminderEnabled) {
      await service.scheduleReminder(_reminderTime.hour, _reminderTime.minute);
    }
    if (!mounted) return;
    setState(() => _message = text);
  }

  Future<void> _sendTest() async {
    final allowed = await NotificationService.instance.requestPermission();
    if (!allowed) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please allow notifications for this app.'),
        ),
      );
      return;
    }
    await NotificationService.instance.showTestNotification();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Daily reminder'),
            subtitle: Text(
              _reminderEnabled
                  ? 'Reminder set for ${_reminderTime.format(context)}'
                  : 'Off',
            ),
            value: _reminderEnabled,
            onChanged: _toggleReminder,
          ),
          if (_reminderEnabled)
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Reminder time'),
              subtitle: Text(_reminderTime.format(context)),
              onTap: _pickTime,
            ),
          ListTile(
            leading: const Icon(Icons.edit_notifications_outlined),
            title: const Text('Reminder message'),
            subtitle: Text(_message),
            onTap: _editMessage,
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Send test notification'),
            onTap: _sendTest,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(_lastEntryText),
          ),
        ],
      ),
    );
  }
}