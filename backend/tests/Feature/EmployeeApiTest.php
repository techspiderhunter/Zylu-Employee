<?php

namespace Tests\Feature;

use App\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_it_highlights_only_active_employees_with_more_than_five_years(): void
    {
        $today = now()->startOfDay();

        // 1. Active + 5 years + 1 day -> highlighted
        $activeVeteran = Employee::create([
            'name' => 'Active Veteran',
            'email' => 'veteran@zylu.co',
            'department' => 'Engineering',
            'designation' => 'Staff Engineer',
            'joined_at' => $today->copy()->subYears(5)->subDay()->toDateString(),
            'is_active' => true,
        ]);

        // 2. Active + exactly 5 years -> NOT highlighted
        $exactFiveYears = Employee::create([
            'name' => 'Exact Five',
            'email' => 'exact5@zylu.co',
            'department' => 'Product',
            'designation' => 'PM',
            'joined_at' => $today->copy()->subYears(5)->toDateString(),
            'is_active' => true,
        ]);

        // 3. Inactive + 8 years -> NOT highlighted
        $inactiveVeteran = Employee::create([
            'name' => 'Inactive Veteran',
            'email' => 'inactive@zylu.co',
            'department' => 'Operations',
            'designation' => 'Manager',
            'joined_at' => $today->copy()->subYears(8)->toDateString(),
            'is_active' => false,
        ]);

        // 4. Active + 2 years -> NOT highlighted
        $recentHire = Employee::create([
            'name' => 'Recent Hire',
            'email' => 'recent@zylu.co',
            'department' => 'Design',
            'designation' => 'Designer',
            'joined_at' => $today->copy()->subYears(2)->toDateString(),
            'is_active' => true,
        ]);

        $response = $this->getJson('/api/employees');

        $response->assertOk()
            ->assertJsonPath('meta.total', 4)
            ->assertJsonPath('meta.highlighted_count', 1);

        $byId = collect($response->json('data'))->keyBy('id');

        $this->assertTrue($byId[$activeVeteran->id]['is_highlighted']);
        $this->assertFalse($byId[$exactFiveYears->id]['is_highlighted']);
        $this->assertFalse($byId[$inactiveVeteran->id]['is_highlighted']);
        $this->assertFalse($byId[$recentHire->id]['is_highlighted']);
    }

    public function test_it_filters_employees_by_status_and_search(): void
    {
        $today = now()->startOfDay();

        Employee::create([
            'name' => 'Alice Long',
            'email' => 'alice@zylu.co',
            'department' => 'Engineering',
            'designation' => 'Architect',
            'joined_at' => $today->copy()->subYears(6)->toDateString(),
            'is_active' => true,
        ]);

        Employee::create([
            'name' => 'Bob Short',
            'email' => 'bob@zylu.co',
            'department' => 'Sales',
            'designation' => 'Executive',
            'joined_at' => $today->copy()->subYear()->toDateString(),
            'is_active' => false,
        ]);

        $this->getJson('/api/employees?status=highlighted')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Alice Long');

        $this->getJson('/api/employees?status=inactive')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Bob Short');

        $this->getJson('/api/employees?search=Sales')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Bob Short');
    }

    public function test_it_creates_updates_and_deletes_an_employee(): void
    {
        $payload = [
            'name' => 'Neha Kapoor',
            'email' => 'neha.kapoor@zylu.co',
            'department' => 'Engineering',
            'designation' => 'Backend Engineer',
            'joined_at' => now()->subYears(6)->toDateString(),
            'is_active' => true,
        ];

        $createResponse = $this->postJson('/api/employees', $payload);
        $createResponse->assertCreated()
            ->assertJsonPath('data.name', 'Neha Kapoor')
            ->assertJsonPath('data.is_highlighted', true);

        $id = $createResponse->json('data.id');

        // Deactivating should remove the green highlight
        $this->patchJson("/api/employees/{$id}", ['is_active' => false])
            ->assertOk()
            ->assertJsonPath('data.is_active', false)
            ->assertJsonPath('data.is_highlighted', false);

        $this->deleteJson("/api/employees/{$id}")
            ->assertNoContent();

        $this->assertDatabaseMissing('employees', ['id' => $id]);
    }

    public function test_it_validates_employee_creation(): void
    {
        $this->postJson('/api/employees', [
            'name' => '',
            'email' => 'not-an-email',
            'joined_at' => now()->addDay()->toDateString(),
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'email', 'department', 'designation', 'joined_at']);
    }
}
