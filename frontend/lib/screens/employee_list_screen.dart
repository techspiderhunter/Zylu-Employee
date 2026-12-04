import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../services/employee_api_service.dart';
import '../widgets/add_employee_dialog.dart';
import '../widgets/employee_card.dart';

enum EmployeeFilter { all, highlighted, active, inactive }

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({
    super.key,
    this.apiService,
  });

  final EmployeeApiService? apiService;

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  late final EmployeeApiService _api;
  final TextEditingController _searchController = TextEditingController();

  List<Employee> _employees = const [];
  bool _isLoading = true;
  String? _error;
  EmployeeFilter _filter = EmployeeFilter.all;
  String _searchQuery = '';
  final Set<int> _updatingIds = <int>{};

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? EmployeeApiService();
    _loadEmployees();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final employees = await _api.fetchEmployees();
      if (!mounted) return;
      setState(() {
        _employees = employees;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<Employee> get _filteredEmployees {
    return _employees.where((employee) {
      final matchesFilter = switch (_filter) {
        EmployeeFilter.all => true,
        EmployeeFilter.highlighted => employee.isHighlighted,
        EmployeeFilter.active => employee.isActive,
        EmployeeFilter.inactive => !employee.isActive,
      };
      if (!matchesFilter) return false;

      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return employee.name.toLowerCase().contains(q) ||
          employee.email.toLowerCase().contains(q) ||
          employee.department.toLowerCase().contains(q) ||
          employee.designation.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _toggleActive(Employee employee, bool newValue) async {
    setState(() => _updatingIds.add(employee.id));
    try {
      final updated = await _api.toggleEmployeeActive(employee.id, newValue);
      if (!mounted) return;
      setState(() {
        _employees = _employees
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update employee: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(employee.id));
      }
    }
  }

  Future<void> _openAddEmployeeDialog() async {
    final input = await showDialog<NewEmployeeInput>(
      context: context,
      builder: (_) => const AddEmployeeDialog(),
    );
    if (input == null) return;

    try {
      final created = await _api.createEmployee(
        name: input.name,
        email: input.email,
        department: input.department,
        designation: input.designation,
        joinedAt: input.joinedAt,
        isActive: input.isActive,
      );
      if (!mounted) return;
      setState(() {
        _employees = [..._employees, created]
          ..sort((a, b) => a.name.compareTo(b.name));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${created.name}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add employee: $e')),
      );
    }
  }

  Future<void> _openEditEmployeeDialog(Employee employee) async {
    final input = await showDialog<NewEmployeeInput>(
      context: context,
      builder: (_) => AddEmployeeDialog(employee: employee),
    );
    if (input == null) return;

    setState(() => _updatingIds.add(employee.id));
    try {
      final updated = await _api.updateEmployee(
        employee.id,
        name: input.name,
        email: input.email,
        department: input.department,
        designation: input.designation,
        joinedAt: input.joinedAt,
        isActive: input.isActive,
      );
      if (!mounted) return;
      setState(() {
        _employees = _employees
            .map((item) => item.id == updated.id ? updated : item)
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated ${updated.name}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update employee: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(employee.id));
      }
    }
  }

  Future<void> _confirmDeleteEmployee(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Remove ${employee.name} from the directory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _updatingIds.add(employee.id));
    try {
      await _api.deleteEmployee(employee.id);
      if (!mounted) return;
      setState(() {
        _employees =
            _employees.where((item) => item.id != employee.id).toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted ${employee.name}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete employee: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _updatingIds.remove(employee.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final highlightedCount = _employees.where((e) => e.isHighlighted).length;
    final activeCount = _employees.where((e) => e.isActive).length;
    final inactiveCount = _employees.length - activeCount;
    final visibleEmployees = _filteredEmployees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zylu Employees'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadEmployees,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddEmployeeDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Employee'),
      ),
      body: Column(
        children: [
          _SummaryHeader(
            total: _employees.length,
            highlighted: highlightedCount,
            active: activeCount,
            inactive: inactiveCount,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name, department, or designation...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (value) => setState(() => _searchQuery = value.trim()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip(EmployeeFilter.all, 'All'),
                const SizedBox(width: 8),
                _buildFilterChip(
                  EmployeeFilter.highlighted,
                  'Active > 5 Yrs ($highlightedCount)',
                  isGreen: true,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(EmployeeFilter.active, 'Active'),
                const SizedBox(width: 8),
                _buildFilterChip(EmployeeFilter.inactive, 'Inactive'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _buildBody(visibleEmployees),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    EmployeeFilter filter,
    String label, {
    bool isGreen = false,
  }) {
    final selected = _filter == filter;
    return FilterChip(
      label: Text(label),
      selected: selected,
      selectedColor: isGreen ? Colors.green.shade100 : null,
      checkmarkColor: isGreen ? Colors.green.shade800 : null,
      onSelected: (_) => setState(() => _filter = filter),
    );
  }

  Widget _buildBody(List<Employee> visibleEmployees) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                'Unable to load employees',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadEmployees,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (visibleEmployees.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 48, color: Colors.grey.shade500),
            const SizedBox(height: 8),
            const Text('No employees match your current filter.'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadEmployees,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: visibleEmployees.length,
        itemBuilder: (context, index) {
          final employee = visibleEmployees[index];
          return EmployeeCard(
            employee: employee,
            isUpdating: _updatingIds.contains(employee.id),
            onToggleActive: (value) => _toggleActive(employee, value),
            onEdit: () => _openEditEmployeeDialog(employee),
            onDelete: () => _confirmDeleteEmployee(employee),
          );
        },
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.total,
    required this.highlighted,
    required this.active,
    required this.inactive,
  });

  final int total;
  final int highlighted;
  final int active;
  final int inactive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          _StatTile(label: 'Total', value: total, color: Colors.blueGrey),
          const SizedBox(width: 8),
          _StatTile(
            label: 'Active > 5 Yrs',
            value: highlighted,
            color: Colors.green,
          ),
          const SizedBox(width: 8),
          _StatTile(label: 'Active', value: active, color: Colors.teal),
          const SizedBox(width: 8),
          _StatTile(label: 'Inactive', value: inactive, color: Colors.grey),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.shade200),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color.shade900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: color.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
