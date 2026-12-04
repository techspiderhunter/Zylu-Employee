<?php

namespace Database\Seeders;

use App\Models\Employee;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    /**
     * Seed realistic employees covering active/inactive and >5 / <=5 year boundaries.
     */
    public function run(): void
    {
        $today = now()->startOfDay();

        $employees = [
            [
                'name' => 'Aarav Sharma',
                'email' => 'aarav.sharma@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Staff Software Engineer',
                'joined_at' => $today->copy()->subYears(7)->subMonths(4)->toDateString(),
                'is_active' => true, // Highlighted (> 5 yrs & active)
            ],
            [
                'name' => 'Priya Nair',
                'email' => 'priya.nair@zylu.co',
                'department' => 'Product',
                'designation' => 'Principal Product Manager',
                'joined_at' => $today->copy()->subYears(6)->subMonths(2)->toDateString(),
                'is_active' => true, // Highlighted (> 5 yrs & active)
            ],
            [
                'name' => 'Rohan Mehta',
                'email' => 'rohan.mehta@zylu.co',
                'department' => 'Design',
                'designation' => 'Lead UI/UX Designer',
                'joined_at' => $today->copy()->subYears(5)->subDay()->toDateString(),
                'is_active' => true, // Highlighted (5 yrs + 1 day & active)
            ],
            [
                'name' => 'Ananya Iyer',
                'email' => 'ananya.iyer@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Senior Backend Engineer',
                'joined_at' => $today->copy()->subYears(5)->toDateString(),
                'is_active' => true, // Boundary: exactly 5 yrs -> NOT highlighted
            ],
            [
                'name' => 'Vikram Patel',
                'email' => 'vikram.patel@zylu.co',
                'department' => 'Operations',
                'designation' => 'Operations Director',
                'joined_at' => $today->copy()->subYears(8)->subMonths(1)->toDateString(),
                'is_active' => false, // Inactive + > 5 yrs -> NOT highlighted
            ],
            [
                'name' => 'Sneha Kulkarni',
                'email' => 'sneha.kulkarni@zylu.co',
                'department' => 'Engineering',
                'designation' => 'Flutter Developer',
                'joined_at' => $today->copy()->subYears(2)->subMonths(7)->toDateString(),
                'is_active' => true, // Active + < 5 yrs -> NOT highlighted
            ],
            [
                'name' => 'Kabir Verma',
                'email' => 'kabir.verma@zylu.co',
                'department' => 'People & HR',
                'designation' => 'Talent Partner',
                'joined_at' => $today->copy()->subYears(5)->subMonths(9)->toDateString(),
                'is_active' => true, // Highlighted (> 5 yrs & active)
            ],
            [
                'name' => 'Meera Reddy',
                'email' => 'meera.reddy@zylu.co',
                'department' => 'Sales',
                'designation' => 'Account Executive',
                'joined_at' => $today->copy()->subYears(3)->subMonths(3)->toDateString(),
                'is_active' => false, // Inactive + < 5 yrs -> NOT highlighted
            ],
            [
                'name' => 'Siddharth Rao',
                'email' => 'siddharth.rao@zylu.co',
                'department' => 'Engineering',
                'designation' => 'QA Engineer',
                'joined_at' => $today->copy()->subMonths(9)->toDateString(),
                'is_active' => true, // Active + < 1 yr -> NOT highlighted
            ],
        ];

        foreach ($employees as $employee) {
            Employee::updateOrCreate(
                ['email' => $employee['email']],
                $employee
            );
        }
    }
}
