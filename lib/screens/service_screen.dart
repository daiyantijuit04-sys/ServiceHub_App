import 'package:flutter/material.dart';
import '../main.dart';
import '../models/service_item.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  final _firestoreService = FirestoreService();
  final _authService = AuthService();

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _showServiceDialog({ServiceItem? existing}) async {
    final titleCtrl =
    TextEditingController(text: existing?.serviceTitle ?? '');
    final descCtrl =
    TextEditingController(text: existing?.serviceDescription ?? '');
    String selectedCode = existing?.iconCode ?? ServiceItem.choices.first.code;

    if (!ServiceItem.choices.any((c) => c.code == selectedCode)) {
      selectedCode = ServiceItem.choices.first.code;
    }

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Add Service' : 'Edit Service'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Service Title',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCode,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ServiceItem.choices.map((choice) {
                        return DropdownMenuItem<String>(
                          value: choice.code,
                          child: Row(
                            children: [
                              Icon(
                                choice.iconData,
                                color: const Color(0xFF1D4ED8),
                              ),
                              const SizedBox(width: 10),
                              Text(choice.title),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedCode = val);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 42),
                  ),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    Navigator.pop(ctx);
                    try {
                      if (existing == null) {
                        await _firestoreService.addServiceItem(
                          title: titleCtrl.text,
                          description: descCtrl.text,
                          iconCode: selectedCode,
                        );
                      } else {
                        await _firestoreService.editServiceItem(
                          docId: existing.docId,
                          title: titleCtrl.text,
                          description: descCtrl.text,
                          iconCode: selectedCode,
                        );
                      }
                    } catch (e) {
                      _showMessage('Save failed: $e');
                    }
                  },
                  child: Text(existing == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(ServiceItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete service?'),
        content:
        Text('"${item.serviceTitle}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Delete',
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );

    if (ok != true) return;
    try {
      await _firestoreService.removeServiceItem(item.docId);
    } catch (e) {
      _showMessage('Delete failed: $e');
    }
  }

  Future<void> _handleLogout() async {
    await _authService.logoutUser();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = _authService.currentUser?.email ?? 'Member';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Services'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: _handleLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showServiceDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Service',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ServicePageBackground(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              BlueYellowBanner(
                title: 'ServiceHub Dashboard',
                subtitle: 'Signed in as $userEmail',
                icon: Icons.checklist_rounded,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<List<ServiceItem>>(
                  stream: _firestoreService.streamServicesForUser(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            'Error: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                      );
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return Center(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'No services yet.\nTap "+ Add Service" below to create one!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          color: Colors.white.withValues(alpha: 0.95),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(
                              color: Color(0xFFFACC15),
                              width: 1.5,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF1D4ED8),
                              child: Icon(
                                ServiceItem.iconForCode(item.iconCode),
                                color: const Color(0xFFFACC15),
                              ),
                            ),
                            title: Text(
                              item.serviceTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            subtitle: Text(item.serviceDescription),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_rounded,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                  onPressed: () =>
                                      _showServiceDialog(existing: item),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red.shade700,
                                  ),
                                  onPressed: () => _confirmDelete(item),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}