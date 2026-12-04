<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\EmployeeResource;
use App\Models\Employee;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Validation\Rule;

class EmployeeController extends Controller
{
    /**
     * Display a listing of employees with optional search and status filters.
     */
    public function index(Request $request): JsonResponse
    {
        $query = Employee::query()->orderBy('name');

        $search = trim((string) $request->query('search', ''));
        if ($search !== '') {
            $like = '%'.$search.'%';
            $query->where(function ($q) use ($like) {
                $q->where('name', 'like', $like)
                    ->orWhere('email', 'like', $like)
                    ->orWhere('department', 'like', $like)
                    ->orWhere('designation', 'like', $like);
            });
        }

        $status = $request->query('status', 'all');
        if ($status === 'active') {
            $query->where('is_active', true);
        } elseif ($status === 'inactive') {
            $query->where('is_active', false);
        }

        $employees = $query->get();

        if ($status === 'highlighted') {
            $employees = $employees
                ->filter(fn (Employee $employee) => $employee->isHighlighted())
                ->values();
        }

        $highlightedCount = $employees
            ->filter(fn (Employee $employee) => $employee->isHighlighted())
            ->count();

        return response()->json([
            'data' => EmployeeResource::collection($employees)->resolve(),
            'meta' => [
                'total' => $employees->count(),
                'highlighted_count' => $highlightedCount,
            ],
        ]);
    }

    /**
     * Store a newly created employee.
     */
    public function store(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:120'],
            'email' => ['required', 'email', 'max:255', 'unique:employees,email'],
            'department' => ['required', 'string', 'max:80'],
            'designation' => ['required', 'string', 'max:80'],
            'joined_at' => ['required', 'date', 'before_or_equal:today'],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        $employee = Employee::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'department' => $validated['department'],
            'designation' => $validated['designation'],
            'joined_at' => $validated['joined_at'],
            'is_active' => $validated['is_active'] ?? true,
        ]);

        return response()->json([
            'data' => (new EmployeeResource($employee))->resolve(),
        ], Response::HTTP_CREATED);
    }

    /**
     * Update the specified employee.
     */
    public function update(Request $request, Employee $employee): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['sometimes', 'required', 'string', 'max:120'],
            'email' => [
                'sometimes',
                'required',
                'email',
                'max:255',
                Rule::unique('employees', 'email')->ignore($employee->id),
            ],
            'department' => ['sometimes', 'required', 'string', 'max:80'],
            'designation' => ['sometimes', 'required', 'string', 'max:80'],
            'joined_at' => ['sometimes', 'required', 'date', 'before_or_equal:today'],
            'is_active' => ['sometimes', 'boolean'],
        ]);

        $employee->update($validated);

        return response()->json([
            'data' => (new EmployeeResource($employee->fresh()))->resolve(),
        ]);
    }

    /**
     * Remove the specified employee.
     */
    public function destroy(Employee $employee): Response
    {
        $employee->delete();

        return response()->noContent();
    }
}
