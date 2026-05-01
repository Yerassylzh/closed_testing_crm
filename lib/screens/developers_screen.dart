import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../database/database_helper.dart';
import '../models/developer.dart';
import '../models/developer_app.dart';

class DevelopersScreen extends StatefulWidget {
  const DevelopersScreen({super.key});

  @override
  State<DevelopersScreen> createState() => _DevelopersScreenState();
}

class _DevelopersScreenState extends State<DevelopersScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Developer> _developers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDevelopers();
  }

  Future<void> _loadDevelopers() async {
    final devs = await _dbHelper.getAllDevelopers();
    setState(() {
      _developers = devs;
      _isLoading = false;
    });
  }

  Future<void> _addDeveloper() async {
    final result = await showDialog<Developer>(
      context: context,
      builder: (context) => const _AddDeveloperDialog(),
    );

    if (result != null) {
      await _dbHelper.insertDeveloper(result);
      await _loadDevelopers();
    }
  }

  Future<void> _editDeveloper(Developer dev) async {
    final result = await showDialog<Developer>(
      context: context,
      builder: (context) => _AddDeveloperDialog(existingDev: dev),
    );

    if (result != null) {
      await _dbHelper.updateDeveloper(result);
      await _loadDevelopers();
    }
  }

  Future<void> _deleteDeveloper(Developer dev) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Developer?'),
        content: Text('Delete "${dev.name}" and all their apps?'),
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
      await _dbHelper.deleteDeveloper(dev.id!);
      await _loadDevelopers();
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _manageApps(Developer dev) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeveloperAppsScreen(developer: dev),
      ),
    );
    await _loadDevelopers();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: _developers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No developers yet', style: TextStyle(fontSize: 18)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _developers.length,
              itemBuilder: (context, index) {
                final dev = _developers[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        dev.name[0].toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      dev.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chat_bubble_outline),
                          onPressed: () => _launchUrl(dev.chatLink),
                          tooltip: 'Open chat',
                        ),
                        IconButton(
                          icon: const Icon(Icons.apps),
                          onPressed: () => _manageApps(dev),
                          tooltip: 'Manage apps',
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') _editDeveloper(dev);
                            if (value == 'delete') _deleteDeveloper(dev);
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete, color: Colors.red),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: Colors.red)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    children: [
                      if (dev.notes != null && dev.notes!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.notes, size: 16, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  dev.notes!,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                      FutureBuilder<List<DeveloperApp>>(
                        future: _dbHelper.getDeveloperApps(dev.id!),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'No apps added',
                                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                              ),
                            );
                          }
                          return Column(
                            children: snapshot.data!.map((app) => ListTile(
                              leading: const Icon(Icons.android),
                              title: Text(app.name),
                              subtitle: Text(
                                app.link,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.open_in_new, size: 18),
                                onPressed: () => _launchUrl(app.link),
                              ),
                            )).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addDeveloper,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddDeveloperDialog extends StatefulWidget {
  final Developer? existingDev;

  const _AddDeveloperDialog({this.existingDev});

  @override
  State<_AddDeveloperDialog> createState() => _AddDeveloperDialogState();
}

class _AddDeveloperDialogState extends State<_AddDeveloperDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _chatLink;
  late String _notes;

  @override
  void initState() {
    super.initState();
    _name = widget.existingDev?.name ?? '';
    _chatLink = widget.existingDev?.chatLink ?? '';
    _notes = widget.existingDev?.notes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingDev == null ? 'Add Developer' : 'Edit Developer'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'John Doe',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _chatLink,
                decoration: const InputDecoration(
                  labelText: 'Chat Link',
                  hintText: 'https://t.me/username',
                ),
                validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                onSaved: (value) => _chatLink = value!,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _notes,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'From Reddit, quick responder...',
                ),
                maxLines: 2,
                onSaved: (value) => _notes = value ?? '',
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
              Navigator.pop(context, Developer(
                id: widget.existingDev?.id,
                name: _name,
                chatLink: _chatLink,
                notes: _notes.isEmpty ? null : _notes,
              ));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class DeveloperAppsScreen extends StatefulWidget {
  final Developer developer;

  const DeveloperAppsScreen({super.key, required this.developer});

  @override
  State<DeveloperAppsScreen> createState() => _DeveloperAppsScreenState();
}

class _DeveloperAppsScreenState extends State<DeveloperAppsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<DeveloperApp> _apps = [];

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final apps = await _dbHelper.getDeveloperApps(widget.developer.id!);
    setState(() => _apps = apps);
  }

  Future<void> _addApp() async {
    final result = await showDialog<DeveloperApp>(
      context: context,
      builder: (context) => const _AddDevAppDialog(),
    );

    if (result != null) {
      await _dbHelper.insertDeveloperApp(result.copyWith(developerId: widget.developer.id!));
      await _loadApps();
    }
  }

  Future<void> _deleteApp(int id) async {
    await _dbHelper.deleteDeveloperApp(id);
    await _loadApps();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.developer.name}\'s Apps'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _apps.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.apps, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No apps yet', style: TextStyle(fontSize: 18)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _apps.length,
              itemBuilder: (context, index) {
                final app = _apps[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.android),
                    title: Text(app.name),
                    subtitle: Text(
                      app.link,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 12,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteApp(app.id!),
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

class _AddDevAppDialog extends StatefulWidget {
  const _AddDevAppDialog();

  @override
  State<_AddDevAppDialog> createState() => _AddDevAppDialogState();
}

class _AddDevAppDialogState extends State<_AddDevAppDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _link;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Developer App'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'App Name',
                hintText: 'Their App Name',
              ),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              onSaved: (value) => _name = value!,
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'App Link',
                hintText: 'https://play.google.com/store/apps/...',
              ),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              onSaved: (value) => _link = value!,
            ),
          ],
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
              Navigator.pop(context, DeveloperApp(
                developerId: 0,
                name: _name,
                link: _link,
              ));
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
