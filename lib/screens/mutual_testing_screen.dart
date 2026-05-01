import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/database_helper.dart';
import '../models/my_app.dart';
import '../models/developer.dart';
import '../models/mutual_testing.dart';

class MutualTestingScreen extends StatefulWidget {
  const MutualTestingScreen({super.key});

  @override
  State<MutualTestingScreen> createState() => _MutualTestingScreenState();
}

class _MutualTestingScreenState extends State<MutualTestingScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _groupedTesting = [];
  List<MyApp> _myApps = [];
  int? _selectedFilterAppId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final apps = await _dbHelper.getAllMyApps();
    List<Map<String, dynamic>> data;
    
    if (_selectedFilterAppId != null) {
      data = await _dbHelper.getMutualTestingByApp(_selectedFilterAppId!);
    } else {
      data = await _dbHelper.getMutualTestingGroupedByDeveloper();
    }
    
    setState(() {
      _myApps = apps;
      _groupedTesting = data;
      _isLoading = false;
    });
  }

  Future<void> _addMutualTesting() async {
    final myApps = await _dbHelper.getAllMyApps();
    final developers = await _dbHelper.getAllDevelopers();

    if (!mounted) return;

    if (myApps.isEmpty || developers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add apps and developers first')),
      );
      return;
    }

    final result = await showDialog<List<MutualTesting>>(
      context: context,
      builder: (context) => _AddMutualTestingDialog(
        myApps: myApps,
        developers: developers,
      ),
    );

    if (result != null && result.isNotEmpty) {
      for (final mt in result) {
        await _dbHelper.insertMutualTesting(mt);
      }
      await _loadData();
    }
  }

  Future<void> _deleteAllForDeveloper(int developerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Testing?'),
        content: const Text('Remove all testing relationships with this developer?'),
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
      final allEntries = await _dbHelper.getAllMutualTestingForDeveloper(developerId);
      for (final entry in allEntries) {
        if (entry.id != null) {
          await _dbHelper.deleteMutualTesting(entry.id!);
        }
      }
      await _loadData();
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  List<String> _splitConcat(String? value) {
    if (value == null || value.isEmpty) return [];
    return value.split(',');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: Column(
        children: [
          // Filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int?>(
                    initialValue: _selectedFilterAppId,
                    decoration: const InputDecoration(
                      labelText: 'Filter by App',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All Apps')),
                      ..._myApps.map((app) => DropdownMenuItem(
                        value: app.id,
                        child: Text(app.name),
                      )),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedFilterAppId = value);
                      _loadData();
                    },
                  ),
                ),
                if (_selectedFilterAppId != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      setState(() => _selectedFilterAppId = null);
                      _loadData();
                    },
                  ),
                ],
              ],
            ),
          ),
          // List
          Expanded(
            child: _groupedTesting.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sync, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text('No mutual testing yet', style: TextStyle(fontSize: 18)),
                        const SizedBox(height: 8),
                        const Text(
                          'Link your apps with developers',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _groupedTesting.length,
                    itemBuilder: (context, index) {
                      final mt = _groupedTesting[index];
                      final appNames = _splitConcat(mt['app_names']);
                      final appCount = appNames.length;
                      final completedCount = mt['completed_count'] ?? 0;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: completedCount == appCount
                                        ? Colors.green
                                        : Colors.orange,
                                    child: Icon(
                                      completedCount == appCount
                                          ? Icons.check
                                          : Icons.pending,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          mt['developer_name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          'Testing $appCount app${appCount > 1 ? 's' : ''}',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.chat_bubble_outline),
                                    onPressed: () => _launchUrl(mt['developer_chat_link']),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteAllForDeveloper(mt['developer_id']),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              // Apps list
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Your Apps:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...appNames.map((name) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.android, size: 16, color: Colors.grey),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            name,
                                            style: const TextStyle(fontWeight: FontWeight.w500),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMutualTesting,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddMutualTestingDialog extends StatefulWidget {
  final List<MyApp> myApps;
  final List<Developer> developers;

  const _AddMutualTestingDialog({
    required this.myApps,
    required this.developers,
  });

  @override
  State<_AddMutualTestingDialog> createState() => _AddMutualTestingDialogState();
}

class _AddMutualTestingDialogState extends State<_AddMutualTestingDialog> {
  final Set<int> _selectedAppIds = {};
  int? _selectedDeveloperId;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Mutual Testing'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedDeveloperId,
              decoration: const InputDecoration(labelText: 'Developer'),
              items: widget.developers.map((dev) => DropdownMenuItem(
                value: dev.id,
                child: Text(dev.name),
              )).toList(),
              onChanged: (value) => setState(() => _selectedDeveloperId = value),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Your Apps:',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            ...widget.myApps.map((app) => CheckboxListTile(
              title: Text(app.name),
              value: _selectedAppIds.contains(app.id),
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    _selectedAppIds.add(app.id!);
                  } else {
                    _selectedAppIds.remove(app.id);
                  }
                });
              },
              dense: true,
              contentPadding: EdgeInsets.zero,
            )),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: (_selectedAppIds.isNotEmpty && _selectedDeveloperId != null)
              ? () {
                  final result = _selectedAppIds.map((appId) => MutualTesting(
                    myAppId: appId,
                    developerId: _selectedDeveloperId!,
                    screenshotSent: false,
                  )).toList();
                  Navigator.pop(context, result);
                }
              : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
