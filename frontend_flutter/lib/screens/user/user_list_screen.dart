import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/user_service.dart';
import '../../utils/constants.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/zakat_background.dart';
import 'user_form_screen.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<UserModel> _users = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  int _currentUserId = 0;

  // Filters
  final _searchController = TextEditingController();
  String _selectedRole = 'all';
  String _selectedStatus = 'all'; // 'all', 'active', 'inactive'
  int _currentPage = 1;
  bool _hasMore = true;

  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _roleOptions = [
    {'value': 'all', 'label': 'Semua Peran'},
    {'value': 'admin', 'label': 'Admin'},
    {'value': 'user', 'label': 'Operator'},
  ];

  final List<Map<String, String>> _statusOptions = [
    {'value': 'all', 'label': 'Semua Status'},
    {'value': 'active', 'label': 'Aktif'},
    {'value': 'inactive', 'label': 'Nonaktif'},
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadUsers();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _loadCurrentUser() async {
    final userData = await ApiService.getUserData();
    if (userData != null && mounted) {
      setState(() {
        _currentUserId = userData['id'] as int? ?? 0;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMore();
      }
    }
  }

  Future<void> _loadUsers({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _currentPage = 1;
        _hasMore = true;
        _users.clear();
      });
    }

    setState(() {
      _isLoading = isRefresh || _currentPage == 1;
      _errorMessage = null;
    });

    try {
      bool? isActiveFilter;
      if (_selectedStatus == 'active') isActiveFilter = true;
      if (_selectedStatus == 'inactive') isActiveFilter = false;

      final result = await UserService.getUsers(
        page: _currentPage,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        role: _selectedRole == 'all' ? null : _selectedRole,
        isActive: isActiveFilter,
      );

      if (result['success'] == true) {
        final newUsers = result['data'] as List<UserModel>;
        final meta = result['meta'];

        setState(() {
          if (_currentPage == 1) {
            _users = newUsers;
          } else {
            _users.addAll(newUsers);
          }
          _hasMore = meta['current_page'] < meta['last_page'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat data user';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    _currentPage++;
    try {
      bool? isActiveFilter;
      if (_selectedStatus == 'active') isActiveFilter = true;
      if (_selectedStatus == 'inactive') isActiveFilter = false;

      final result = await UserService.getUsers(
        page: _currentPage,
        search: _searchController.text.isEmpty ? null : _searchController.text,
        role: _selectedRole == 'all' ? null : _selectedRole,
        isActive: isActiveFilter,
      );

      if (result['success'] == true) {
        final newUsers = result['data'] as List<UserModel>;
        final meta = result['meta'];

        setState(() {
          _users.addAll(newUsers);
          _hasMore = meta['current_page'] < meta['last_page'];
        });
      }
    } catch (_) {}
    setState(() => _isLoadingMore = false);
  }

  Future<void> _toggleUserStatus(UserModel user) async {
    if (user.id == _currentUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda tidak dapat menonaktifkan akun Anda sendiri!'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      final result = await UserService.toggleUserStatus(user.id);
      if (result['success'] == true) {
        setState(() {
          final idx = _users.indexWhere((u) => u.id == user.id);
          if (idx != -1) {
            _users[idx] = UserModel(
              id: user.id,
              name: user.name,
              email: user.email,
              phone: user.phone,
              role: user.role,
              isActive: !user.isActive,
              createdAt: user.createdAt,
            );
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status ${user.name} berhasil diperbarui'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal memperbarui status user'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kesalahan: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _deleteUser(UserModel user) async {
    if (user.id == _currentUserId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda tidak dapat menghapus akun Anda sendiri!'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus user ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final result = await UserService.deleteUser(user.id);
        if (result['success'] == true) {
          setState(() {
            _users.removeWhere((u) => u.id == user.id);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('User ${user.name} berhasil dihapus'),
              backgroundColor: AppColors.success,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Gagal menghapus user'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Kesalahan: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppSizes.paddingLarge),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filter User', style: AppTextStyles.heading3),
                  const SizedBox(height: AppSizes.paddingMedium),
                  
                  // Role Filter
                  const Text('Peran User', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppSizes.paddingSmall),
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _roleOptions.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['value'],
                        child: Text(opt['label']!),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setModalState(() {
                        _selectedRole = val ?? 'all';
                      });
                    },
                  ),
                  const SizedBox(height: AppSizes.paddingMedium),

                  // Status Filter
                  const Text('Status Akun', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppSizes.paddingSmall),
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: _statusOptions.map((opt) {
                      return DropdownMenuItem<String>(
                        value: opt['value'],
                        child: Text(opt['label']!),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setModalState(() {
                        _selectedStatus = val ?? 'all';
                      });
                    },
                  ),
                  const SizedBox(height: AppSizes.paddingLarge),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadUsers(isRefresh: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Terapkan Filter'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZakatBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Manajemen User'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
              tooltip: 'Filter',
            ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingMedium),
              color: Theme.of(context).cardTheme.color ?? Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Cari user...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onSubmitted: (_) => _loadUsers(isRefresh: true),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadUsers(isRefresh: true);
                      },
                    ),
                  ],
                ],
              ),
            ),

            // User List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_errorMessage!, style: AppTextStyles.bodyLarge, textAlign: TextAlign.center),
                                const SizedBox(height: AppSizes.paddingMedium),
                                ElevatedButton(
                                  onPressed: () => _loadUsers(isRefresh: true),
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _users.isEmpty
                          ? const EmptyState(
                              title: 'Tidak Ada User',
                              message: 'Tidak ditemukan data user dengan filter saat ini.',
                              icon: Icons.people_outline,
                            )
                          : RefreshIndicator(
                              onRefresh: () => _loadUsers(isRefresh: true),
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(AppSizes.paddingSmall),
                                itemCount: _users.length + (_isLoadingMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == _users.length) {
                                    return const Padding(
                                      padding: EdgeInsets.all(16),
                                      child: Center(child: CircularProgressIndicator()),
                                    );
                                  }

                                  final user = _users[index];
                                  final isSelf = user.id == _currentUserId;

                                  return Card(
                                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          // Initial Icon / Avatar
                                          CircleAvatar(
                                            backgroundColor: user.isAdmin
                                                ? Theme.of(context).colorScheme.primaryContainer
                                                : Theme.of(context).colorScheme.secondaryContainer,
                                            backgroundImage: user.avatarUrl != null && user.avatarUrl!.isNotEmpty
                                                ? NetworkImage(user.avatarUrl!)
                                                : null,
                                            child: user.avatarUrl == null || user.avatarUrl!.isEmpty
                                                ? Text(
                                                    user.name.substring(0, 1).toUpperCase(),
                                                    style: TextStyle(
                                                      color: user.isAdmin
                                                          ? Theme.of(context).colorScheme.onPrimaryContainer
                                                          : Theme.of(context).colorScheme.onSecondaryContainer,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(width: 14),
 
                                          // Info Detail
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        user.name,
                                                        style: AppTextStyles.bodyLarge.copyWith(
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                    if (isSelf) ...[
                                                      const SizedBox(width: 6),
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                        decoration: BoxDecoration(
                                                          color: Colors.grey.withOpacity(0.15),
                                                          borderRadius: BorderRadius.circular(4),
                                                        ),
                                                        child: const Text(
                                                          'SAYA',
                                                          style: TextStyle(
                                                            fontSize: 9,
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(user.email, style: AppTextStyles.bodySmall),
                                                if (user.phone != null && user.phone!.isNotEmpty) ...[
                                                  const SizedBox(height: 2),
                                                  Text(user.phone!, style: AppTextStyles.bodySmall),
                                                ],
                                                const SizedBox(height: 6),
                                                // Roles Badges
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: user.isAdmin
                                                        ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5)
                                                        : Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.5),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    user.role.toUpperCase(),
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                      color: user.isAdmin
                                                          ? Theme.of(context).colorScheme.onPrimaryContainer
                                                          : Theme.of(context).colorScheme.onSecondaryContainer,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),

                                          // Actions
                                          Column(
                                            children: [
                                              Row(
                                                children: [
                                                  // Edit Button
                                                  IconButton(
                                                    icon: const Icon(Icons.edit_outlined, size: 20),
                                                    onPressed: () async {
                                                      final needRefresh = await Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (context) => UserFormScreen(user: user),
                                                        ),
                                                      );
                                                      if (needRefresh == true) {
                                                        _loadUsers(isRefresh: true);
                                                      }
                                                    },
                                                  ),
                                                  // Delete Button
                                                  IconButton(
                                                    icon: Icon(Icons.delete_outline,
                                                        color: isSelf ? Colors.grey : AppColors.error,
                                                        size: 20),
                                                    onPressed: isSelf ? null : () => _deleteUser(user),
                                                  ),
                                                ],
                                              ),
                                              // Toggle Status Switch
                                              Switch(
                                                value: user.isActive,
                                                onChanged: isSelf
                                                    ? null
                                                    : (val) => _toggleUserStatus(user),
                                                activeColor: AppColors.primary,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            final needRefresh = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const UserFormScreen()),
            );
            if (needRefresh == true) {
              _loadUsers(isRefresh: true);
            }
          },
          backgroundColor: AppColors.primary,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}
