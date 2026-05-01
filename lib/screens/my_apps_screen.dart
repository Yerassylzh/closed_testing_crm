import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/my_app.dart';
import '../models/google_group.dart';

class MyAppsScreen extends StatefulWidget {
  const MyAppsScreen({super.key});

  @override
  State<MyAppsScreen> createState() => _MyAppsScreenState();
}

class _MyAppsScreenState extends State<MyAppsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _apps = [];
  List<GoogleGroup> _groups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final apps = await _dbHelper.getMyAppsWithGroups();
    final groups = await _dbHelper.getAllGoogleGroups();
    setState(() {
      _apps = apps;
      _groups = groups;
      _isLoading = false;
    });
  }

  Future<void> _addApp() async {
    final result = await showDialog<MyApp>(
      context: context,
      builder: (context) => _AddAppDialog(groups: _groups),
    );

    if (result != null) {
      await _dbHelper.insertMyApp(result);
      await _loadData();
    }
  }

  Future<void> _editApp(Map<String, dynamic> appData) async {
    final app = MyApp(
      id: appData['id'],
      name: appData['name'],
      packageId: appData['package_id'],
      googleGroupId: appData['google_group_id'],
      status: appData['status'],
      testingStartDate: appData['testing_start_date'],
    );

    final result = await showDialog<MyApp>(
      context: context,
      builder: (context) => _AddAppDialog(
        groups: _groups,
        existingApp: app,
      ),
    );

    if (result != null) {
      await _dbHelper.updateMyApp(result);
      await _loadData();
    }
  }

  Future<void> _deleteApp(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete App?'),
        content: const Text('This will delete the app and all associated mutual testing records.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _dbHelper.deleteMyApp(id);
      await _loadData();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: _apps.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apps, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No apps yet', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap + to add your first app',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _apps.length,
              itemBuilder: (context, index) {
                final app = _apps[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(app['status']),
                      child: const Icon(Icons.android, color: Colors.white),
                    ),
                    title: Text(
                      app['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(app['package_id']),
                        if (app['group_name'] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Group: ${app['group_name']}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                        if (app['testing_start_date'] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Started: ${app['testing_start_date']}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(
                            app['status'].toUpperCase(),
                            style: const TextStyle(fontSize: 10),
                          ),
                          backgroundColor: _getStatusColor(app['status']).withValues(alpha: 0.2),
                          side: BorderSide.none,
                          padding: EdgeInsets.zero,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editApp(app),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteApp(app['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addApp,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddAppDialog extends StatefulWidget {
  final List<GoogleGroup> groups;
  final MyApp? existingApp;

  const _AddAppDialog({required this.groups, this.existingApp});

  @override
  State<_AddAppDialog> createState() => _AddAppDialogState();
}

class _AddAppDialogState extends State<_AddAppDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _packageId;
  int? _groupId;
  late String _status;
  DateTime? _testingStartDate;

  final List<String> _statuses = ['pending', 'active', 'completed'];

  @override
  void initState() {
    super.initState();
    _name = widget.existingApp?.name ?? '';
    _packageId = widget.existingApp?.packageId ?? '';
    _groupId = widget.existingApp?.googleGroupId;
    _status = widget.existingApp?.status ?? 'pending';
    if (widget.existingApp?.testingStartDate != null) {
      _testingStartDate = DateTime.parse(widget.existingApp!.testingStartDate!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingApp == null ? 'Add App' : 'Edit App'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(
                  labelText: 'App Name',
                  hintText: 'My Awesome App',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _packageId,
                decoration: const InputDecoration(
                  labelText: 'Package ID',
                  hintText: 'com.example.myapp',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                onSaved: (value) => _packageId = value!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int?>(
                initialValue: _groupId,
                decoration: const InputDecoration(labelText: 'Google Group'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('None')),
                  ...widget.groups.map((g) => DropdownMenuItem(
                    value: g.id,
                    child: Text(g.name),
                  )),
                ],
                onChanged: (value) => setState(() => _groupId = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: _statuses.map((s) => DropdownMenuItem(
                  value: s,
                  child: Text(s.toUpperCase()),
                )).toList(),
                onChanged: (value) => setState(() => _status = value!),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Testing Start Date'),
                subtitle: Text(_testingStartDate != null
                    ? DateFormat('yyyy-MM-dd').format(_testingStartDate!)
                    : 'Not set'),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _testingStartDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setState(() => _testingStartDate = picked);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              _formKey.currentState!.save();
              Navigator.pop(context, MyApp(
                id: widget.existingApp?.id,
                name: _name,
                packageId: _packageId,
                googleGroupId: _groupId,
                status: _status,
                testingStartDate: _testingStartDate != null
                    ? DateFormat('yyyy-MM-dd').format(_testingStartDate!)
                    : null,
              ));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
