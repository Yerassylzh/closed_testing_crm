import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/google_group.dart';

class GoogleGroupsScreen extends StatefulWidget {
  const GoogleGroupsScreen({super.key});

  @override
  State<GoogleGroupsScreen> createState() => _GoogleGroupsScreenState();
}

class _GoogleGroupsScreenState extends State<GoogleGroupsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<GoogleGroup> _groups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    final groups = await _dbHelper.getAllGoogleGroups();
    setState(() {
      _groups = groups;
      _isLoading = false;
    });
  }

  Future<void> _addGroup() async {
    final result = await showDialog<GoogleGroup>(
      context: context,
      builder: (context) => const _AddGroupDialog(),
    );

    if (result != null) {
      await _dbHelper.insertGoogleGroup(result);
      await _loadGroups();
    }
  }

  Future<void> _editGroup(GoogleGroup group) async {
    final result = await showDialog<GoogleGroup>(
      context: context,
      builder: (context) => _AddGroupDialog(existingGroup: group),
    );

    if (result != null) {
      await _dbHelper.updateGoogleGroup(result);
      await _loadGroups();
    }
  }

  Future<void> _deleteGroup(GoogleGroup group) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group?'),
        content: Text('Delete "${group.name}"?'),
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
      await _dbHelper.deleteGroup(group.id!);
      await _loadGroups();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: _groups.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.group_work, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No groups yet', style: TextStyle(fontSize: 18)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _groups.length,
              itemBuilder: (context, index) {
                final group = _groups[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: const CircleAvatar(
                      child: Icon(Icons.group_work),
                    ),
                    title: Text(
                      group.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy, size: 18),
                          tooltip: 'Copy link',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: group.link));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Link copied')),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _editGroup(group),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteGroup(group),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addGroup,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AddGroupDialog extends StatefulWidget {
  final GoogleGroup? existingGroup;

  const _AddGroupDialog({this.existingGroup});

  @override
  State<_AddGroupDialog> createState() => _AddGroupDialogState();
}

class _AddGroupDialogState extends State<_AddGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _link;

  @override
  void initState() {
    super.initState();
    _name = widget.existingGroup?.name ?? '';
    _link = widget.existingGroup?.link ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingGroup == null ? 'Add Google Group' : 'Edit Group'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: _name,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                hintText: 'Closed Testers Group A',
              ),
              validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
              onSaved: (value) => _name = value!,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: _link,
              decoration: const InputDecoration(
                labelText: 'Group Link',
                hintText: 'https://groups.google.com/...',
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
              Navigator.pop(context, GoogleGroup(
                id: widget.existingGroup?.id,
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
