import 'package:flutter/material.dart';

import '../models/employee.dart';

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    super.key,
    required this.employee,
    required this.onToggleActive,
    this.onEdit,
    this.onDelete,
    this.isUpdating = false,
  });

  final Employee employee;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    final highlighted = employee.isHighlighted;
    final cardColor = highlighted
        ? Colors.green.shade50
        : Theme.of(context).colorScheme.surface;
    final borderColor =
        highlighted ? Colors.green.shade400 : Colors.grey.shade300;

    return Card(
      key: ValueKey('employee-card-${employee.id}'),
      color: cardColor,
      elevation: highlighted ? 2 : 0.5,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: borderColor,
          width: highlighted ? 1.6 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: highlighted
                      ? Colors.green.shade600
                      : (employee.isActive
                          ? Colors.blueGrey.shade600
                          : Colors.grey.shade400),
                  foregroundColor: Colors.white,
                  child: Text(
                    employee.name.isNotEmpty
                        ? employee.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            employee.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          if (highlighted)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.green.shade500,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified,
                                    size: 14,
                                    color: Colors.green.shade800,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '5+ Yrs Active',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.green.shade900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${employee.designation} • ${employee.department}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        employee.email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Switch(
                      value: employee.isActive,
                      onChanged: isUpdating ? null : onToggleActive,
                      activeThumbColor:
                          highlighted ? Colors.green.shade700 : null,
                    ),
                    Text(
                      employee.isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: employee.isActive
                            ? (highlighted
                                ? Colors.green.shade800
                                : Colors.teal.shade700)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Joined: ${employee.formattedJoinDate}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: highlighted
                            ? Colors.green.shade200.withValues(alpha: 0.6)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${employee.yearsOfService.toStringAsFixed(1)} yrs',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: highlighted
                              ? Colors.green.shade900
                              : Colors.grey.shade800,
                        ),
                      ),
                    ),
                    if (onEdit != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        key: ValueKey('edit-employee-${employee.id}'),
                        tooltip: 'Edit',
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        onPressed: isUpdating ? null : onEdit,
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                    if (onDelete != null)
                      IconButton(
                        key: ValueKey('delete-employee-${employee.id}'),
                        tooltip: 'Delete',
                        visualDensity: VisualDensity.compact,
                        iconSize: 18,
                        color: Colors.red.shade600,
                        onPressed: isUpdating ? null : onDelete,
                        icon: const Icon(Icons.delete_outline),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
