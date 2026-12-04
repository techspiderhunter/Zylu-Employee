import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zylu_employee_app/models/employee.dart';
import 'package:zylu_employee_app/screens/employee_list_screen.dart';
import 'package:zylu_employee_app/services/employee_api_service.dart';

void main() {
  group('Employee highlight business rule', () {
    final referenceDate = DateTime(2026, 12, 3);

    test('highlights active employee with 5 years + 1 day', () {
      expect(
        Employee.computeIsHighlighted(
          DateTime(2021, 12, 2),
          true,
          asOf: referenceDate,
        ),
        isTrue,
      );
    });

    test('does NOT highlight active employee with exactly 5 years', () {
      expect(
        Employee.computeIsHighlighted(
          DateTime(2021, 12, 3),
          true,
          asOf: referenceDate,
        ),
        isFalse,
      );
    });

    test('does NOT highlight inactive employee with more than 5 years', () {
      expect(
        Employee.computeIsHighlighted(
          DateTime(2018, 1, 1),
          false,
          asOf: referenceDate,
        ),
        isFalse,
      );
    });

    test('does NOT highlight active employee with less than 5 years', () {
      expect(
        Employee.computeIsHighlighted(
          DateTime(2024, 6, 1),
          true,
          asOf: referenceDate,
        ),
        isFalse,
      );
    });
  });

  group('EmployeeListScreen widget tests', () {
    testWidgets('renders green highlight for active > 5 years employees',
        (tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 1,
                'name': 'Aarav Sharma',
                'email': 'aarav@zylu.co',
                'department': 'Engineering',
                'designation': 'Staff Engineer',
                'joined_at': '2019-06-15',
                'is_active': true,
                'years_of_service': 7.5,
                'is_highlighted': true,
              },
              {
                'id': 2,
                'name': 'Vikram Patel',
                'email': 'vikram@zylu.co',
                'department': 'Operations',
                'designation': 'Director',
                'joined_at': '2018-01-10',
                'is_active': false,
                'years_of_service': 8.9,
                'is_highlighted': false,
              },
              {
                'id': 3,
                'name': 'Sneha Kulkarni',
                'email': 'sneha@zylu.co',
                'department': 'Engineering',
                'designation': 'Flutter Developer',
                'joined_at': '2024-05-01',
                'is_active': true,
                'years_of_service': 2.6,
                'is_highlighted': false,
              },
            ],
            'meta': {'total': 3, 'highlighted_count': 1},
          }),
          200,
        );
      });

      final api = EmployeeApiService(
        baseUrl: 'http://127.0.0.1:8000/api',
        client: mockClient,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: EmployeeListScreen(apiService: api),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Vikram Patel'), findsOneWidget);
      expect(find.text('Sneha Kulkarni'), findsOneWidget);

      // Only Aarav Sharma gets the 5+ Yrs Active badge
      expect(find.text('5+ Yrs Active'), findsOneWidget);

      final aaravCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-1')),
      );
      final vikramCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-2')),
      );
      final snehaCard = tester.widget<Card>(
        find.byKey(const ValueKey('employee-card-3')),
      );

      expect(aaravCard.color, Colors.green.shade50);
      expect(vikramCard.color, isNot(Colors.green.shade50));
      expect(snehaCard.color, isNot(Colors.green.shade50));
    });

    testWidgets('edits and deletes an employee from the list', (tester) async {
      final employees = <Map<String, dynamic>>[
        {
          'id': 1,
          'name': 'Aarav Sharma',
          'email': 'aarav@zylu.co',
          'department': 'Engineering',
          'designation': 'Staff Engineer',
          'joined_at': '2019-06-15',
          'is_active': true,
          'years_of_service': 7.5,
          'is_highlighted': true,
        },
      ];

      final mockClient = MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'data': employees,
              'meta': {'total': employees.length, 'highlighted_count': 1},
            }),
            200,
          );
        }
        if (request.method == 'PATCH') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final updated = {
            ...employees.first,
            ...body,
          };
          employees[0] = updated;
          return http.Response(jsonEncode({'data': updated}), 200);
        }
        if (request.method == 'DELETE') {
          employees.clear();
          return http.Response('', 204);
        }
        return http.Response('Not found', 404);
      });

      final api = EmployeeApiService(
        baseUrl: 'http://127.0.0.1:8000/api',
        client: mockClient,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: EmployeeListScreen(apiService: api),
        ),
      );
      await tester.pumpAndSettle();

      // Edit employee
      await tester.tap(find.byKey(const ValueKey('edit-employee-1')));
      await tester.pumpAndSettle();
      expect(find.text('Edit Employee'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Aarav Mehta',
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsNothing);

      // Delete employee
      await tester.tap(find.byKey(const ValueKey('delete-employee-1')));
      await tester.pumpAndSettle();
      expect(find.text('Delete Employee'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Aarav Mehta'), findsNothing);
      expect(find.text('No employees match your current filter.'), findsOneWidget);
    });
  });
}
