// main.dart
//
// Praktikum 8 — Model User & Model Admin
// NIM 20240801192 -> N = 129
//   ID User  = 1499 + 129 = 1628
//   ID Admin =  792 + 129 = 921

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'config/nim_config.dart';
import 'l10n/app_localizations.dart';
import 'models/admin.dart';
import 'models/user_model.dart';
import 'services/admin_service.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

// ==========================================
// MAIN APP
// ==========================================

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale locale = const Locale('id');

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Direktori Mahasiswa',
      locale: locale,
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: RootScreen(
        onLanguageChanged: (value) {
          setState(() {
            locale = Locale(value);
          });
        },
      ),
    );
  }
}

// ==========================================
// ROOT — TAB PENGGUNA & ADMIN
// ==========================================

class RootScreen extends StatefulWidget {
  final Function(String) onLanguageChanged;

  const RootScreen({super.key, required this.onLanguageChanged});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  final GlobalKey<UserListScreenState> _userKey =
      GlobalKey<UserListScreenState>();
  final GlobalKey<AdminListScreenState> _adminKey =
      GlobalKey<AdminListScreenState>();

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _index == 0 ? language.userTab : language.adminTab,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: language.language,
            onSelected: widget.onLanguageChanged,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'id', child: Text('Bahasa Indonesia')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          UserListScreen(key: _userKey),
          AdminListScreen(key: _adminKey),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => const ApiTesterScreen(),
                  ),
                ).then((_) => _userKey.currentState?.refreshData());
              },
              icon: const Icon(Icons.api),
              label: const Text('Test API'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: language.userTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: const Icon(Icons.admin_panel_settings),
            label: language.adminTab,
          ),
        ],
      ),
    );
  }
}

// ==========================================
// PAGE 1 — DAFTAR USER
// ==========================================

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => UserListScreenState();
}

class UserListScreenState extends State<UserListScreen> {
  late Future<List<User>> futureUsers;

  @override
  void initState() {
    super.initState();
    futureUsers = _loadUsers();
  }

  Future<List<User>> _loadUsers() async {
    final data = await ApiService.getUsers();
    return data
        .whereType<Map>()
        .map((e) => User.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  void refreshData() {
    setState(() {
      futureUsers = _loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return FutureBuilder<List<User>>(
      future: futureUsers,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _ErrorView(
            message: language.errorMessage,
            retryLabel: language.retry,
            onRetry: refreshData,
          );
        }

        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return Center(child: Text(language.noData));
        }

        return RefreshIndicator(
          onRefresh: () async => refreshData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0] : '?',
                      style: const TextStyle(
                        color: Colors.indigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${language.idLabel}: ${user.id} · ${user.email}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) => UserDetailScreen(userId: user.id),
                      ),
                    ).then((_) => refreshData());
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ==========================================
// PAGE 1b — DETAIL USER
// ==========================================

class UserDetailScreen extends StatefulWidget {
  final int userId;

  const UserDetailScreen({super.key, required this.userId});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Future<User> futureUser;

  @override
  void initState() {
    super.initState();
    futureUser = _load();
  }

  Future<User> _load() async {
    final data = await ApiService.getUser(widget.userId);
    return User.fromJson(data);
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(language.detailTitle)),
      body: FutureBuilder<User>(
        future: futureUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return _ErrorView(
              message: snapshot.error?.toString() ?? language.errorMessage,
              retryLabel: language.retry,
              onRetry: () => setState(() => futureUser = _load()),
            );
          }

          final user = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DetailHeader(
                initial: user.name.isNotEmpty ? user.name[0] : '?',
                name: user.name,
                subtitle: user.email,
              ),
              const SizedBox(height: 16),
              _InfoTile(
                icon: Icons.badge_outlined,
                label: language.idLabel,
                value: user.id.toString(),
              ),
              _InfoTile(
                icon: Icons.person_outline,
                label: language.nameLabel,
                value: user.name,
              ),
              _InfoTile(
                icon: Icons.email_outlined,
                label: language.email,
                value: user.email,
              ),
              _InfoTile(
                icon: Icons.location_city_outlined,
                label: language.city,
                value: user.city,
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==========================================
// PAGE 2 — DAFTAR ADMIN
// ==========================================

class AdminListScreen extends StatefulWidget {
  const AdminListScreen({super.key});

  @override
  State<AdminListScreen> createState() => AdminListScreenState();
}

class AdminListScreenState extends State<AdminListScreen> {
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    futureAdmins = AdminService.getAdmins();
  }

  void refreshData() {
    setState(() {
      futureAdmins = AdminService.getAdmins();
    });
  }

  Future<void> _deleteAdmin(Admin admin) async {
    final language = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(language.deleteAdmin),
        content: Text(
          '${language.deleteConfirm}\n\n${admin.name} (ID ${admin.id})',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(language.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(language.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await AdminService.deleteAdmin(admin.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? language.deleteSuccess : language.deleteFailed,
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
    refreshData();
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return FutureBuilder<List<Admin>>(
      future: futureAdmins,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _ErrorView(
            message: language.errorMessage,
            retryLabel: language.retry,
            onRetry: refreshData,
          );
        }

        final admins = snapshot.data ?? [];
        if (admins.isEmpty) {
          return Center(child: Text(language.noData));
        }

        return RefreshIndicator(
          onRefresh: () async => refreshData(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: admins.length,
            itemBuilder: (context, index) {
              final admin = admins[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.shade100,
                    child: Text(
                      admin.name.isNotEmpty ? admin.name[0] : '?',
                      style: const TextStyle(
                        color: Colors.deepOrange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    admin.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${language.idLabel}: ${admin.id} · ${admin.department}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: language.deleteAdmin,
                    onPressed: () => _deleteAdmin(admin),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            AdminDetailScreen(adminId: admin.id),
                      ),
                    ).then((_) => refreshData());
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// ==========================================
// PAGE 2b — DETAIL ADMIN
// ==========================================

class AdminDetailScreen extends StatefulWidget {
  final int adminId;

  const AdminDetailScreen({super.key, required this.adminId});

  @override
  State<AdminDetailScreen> createState() => _AdminDetailScreenState();
}

class _AdminDetailScreenState extends State<AdminDetailScreen> {
  late Future<Admin> futureAdmin;

  @override
  void initState() {
    super.initState();
    futureAdmin = AdminService.getAdmin(widget.adminId);
  }

  Future<void> _deleteAdmin(Admin admin) async {
    final language = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(language.deleteAdmin),
        content: Text(
          '${language.deleteConfirm}\n\n${admin.name} (ID ${admin.id})',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(language.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(language.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await AdminService.deleteAdmin(admin.id);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? language.deleteSuccess : language.deleteFailed,
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );

    if (success) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final language = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(language.adminDetailTitle)),
      body: FutureBuilder<Admin>(
        future: futureAdmin,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return _ErrorView(
              message: snapshot.error?.toString() ?? language.errorMessage,
              retryLabel: language.retry,
              onRetry: () => setState(
                () => futureAdmin = AdminService.getAdmin(widget.adminId),
              ),
            );
          }

          final admin = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _DetailHeader(
                initial: admin.name.isNotEmpty ? admin.name[0] : '?',
                name: admin.name,
                subtitle: admin.department,
                color: Colors.deepOrange,
              ),
              const SizedBox(height: 16),
              _InfoTile(
                icon: Icons.badge_outlined,
                label: language.idLabel,
                value: admin.id.toString(),
              ),
              _InfoTile(
                icon: Icons.person_outline,
                label: language.nameLabel,
                value: admin.name,
              ),
              _InfoTile(
                icon: Icons.email_outlined,
                label: language.email,
                value: admin.email,
              ),
              _InfoTile(
                icon: Icons.apartment_outlined,
                label: language.department,
                value: admin.department,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _deleteAdmin(admin),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(language.deleteAdmin),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==========================================
// WIDGET PENDUKUNG
// ==========================================

class _DetailHeader extends StatelessWidget {
  final String initial;
  final String name;
  final String subtitle;
  final Color color;

  const _DetailHeader({
    required this.initial,
    required this.name,
    required this.subtitle,
    this.color = Colors.indigo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.indigo),
        title: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        subtitle: Text(
          value.isEmpty ? '-' : value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 50),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PAGE 3 — TESTER CRUD USER (GET/POST/PUT/PATCH/DELETE)
// ==========================================

class ApiTesterScreen extends StatefulWidget {
  final int? initialId;

  const ApiTesterScreen({super.key, this.initialId});

  @override
  State<ApiTesterScreen> createState() => _ApiTesterScreenState();
}

class _ApiTesterScreenState extends State<ApiTesterScreen> {
  String selectedMethod = 'GET';

  final idController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  bool isLoading = false;

  dynamic result;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialId != null) {
      idController.text = widget.initialId.toString();
    }
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendRequest() async {
    final id = int.tryParse(idController.text);

    if (selectedMethod != 'POST' && id == null) {
      showMessage('Masukkan ID pengguna yang valid');
      return;
    }

    if (selectedMethod != 'GET' &&
        selectedMethod != 'DELETE' &&
        nameController.text.trim().isEmpty) {
      showMessage('Nama tidak boleh kosong');
      return;
    }

    if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
        emailController.text.trim().isEmpty) {
      showMessage('Email tidak boleh kosong');
      return;
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      dynamic response;

      switch (selectedMethod) {
        case 'GET':
          response = await ApiService.getUser(id!);
          break;
        case 'POST':
          response = await ApiService.createUser(
            nameController.text.trim(),
            emailController.text.trim(),
          );
          break;
        case 'PUT':
          response = await ApiService.updateUser(
            id!,
            nameController.text.trim(),
            emailController.text.trim(),
          );
          break;
        case 'PATCH':
          response = await ApiService.patchUser(
            id!,
            '${nameController.text.trim()} - Flutter Developer',
          );
          break;
        case 'DELETE':
          final success = await ApiService.deleteUser(id!);
          response = {
            'success': success,
            'message': success
                ? 'Pengguna berhasil dihapus'
                : 'Gagal menghapus pengguna',
          };
          break;
      }

      setState(() {
        result = response;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGet = selectedMethod == 'GET';
    final isPost = selectedMethod == 'POST';
    final isPut = selectedMethod == 'PUT';
    final isPatch = selectedMethod == 'PATCH';
    final isDelete = selectedMethod == 'DELETE';

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Method Tester'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request Configuration',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'ID User dari NIM: ${NimConfig.idUser} '
              '(1499 + N, N = ${NimConfig.n})',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const Text(
              'HTTP Method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selectedMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.api),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'GET',
                  child: Text('GET - Retrieve Data'),
                ),
                DropdownMenuItem(
                  value: 'POST',
                  child: Text('POST - Create Data'),
                ),
                DropdownMenuItem(
                  value: 'PUT',
                  child: Text('PUT - Replace Data'),
                ),
                DropdownMenuItem(
                  value: 'PATCH',
                  child: Text('PATCH - Update Data'),
                ),
                DropdownMenuItem(
                  value: 'DELETE',
                  child: Text('DELETE - Remove Data'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedMethod = value!;
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),
            if (!isPost) ...[
              const Text(
                'User ID',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: 1628',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (!isGet && !isDelete) ...[
              const Text(
                'Name',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan nama pengguna',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (isPost || isPut) ...[
              const Text(
                'Email',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan email pengguna',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.indigo.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isGet
                    ? 'GET: Mengambil data pengguna berdasarkan ID.'
                    : isPost
                        ? 'POST: Mengirim data pengguna baru dengan ID '
                            '${NimConfig.idUser}.'
                        : isPut
                            ? 'PUT: Mengganti nama dan email pengguna.'
                            : isPatch
                                ? 'PATCH: Memperbarui nama pengguna dengan '
                                    'menambahkan teks - Flutter Developer.'
                                : 'DELETE: Menghapus pengguna berdasarkan ID.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : sendRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(
                  isLoading ? 'Sending Request...' : 'Send Request',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),
            if (result != null || errorMessage != null) ...[
              const Text(
                'Response Result',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: errorMessage != null
                      ? Colors.red.withValues(alpha: 0.08)
                      : Colors.green.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: errorMessage != null ? Colors.red : Colors.green,
                  ),
                ),
                child: SelectableText(
                  errorMessage != null
                      ? errorMessage!
                      : const JsonEncoder.withIndent('  ').convert(result),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
