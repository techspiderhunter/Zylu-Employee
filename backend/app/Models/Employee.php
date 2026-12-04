<?php

namespace App\Models;

use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Employee extends Model
{
    use HasFactory;

    protected $fillable = [
        'name',
        'email',
        'department',
        'designation',
        'joined_at',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'joined_at' => 'date:Y-m-d',
            'is_active' => 'boolean',
        ];
    }

    /**
     * Calculate completed years of service as a float rounded to 1 decimal place.
     */
    public function yearsOfService(?CarbonInterface $asOf = null): float
    {
        $referenceDate = ($asOf ?? now())->copy()->startOfDay();
        $joinDate = $this->joined_at->copy()->startOfDay();

        if ($joinDate->greaterThan($referenceDate)) {
            return 0.0;
        }

        $days = $joinDate->diffInDays($referenceDate);

        return round($days / 365.25, 1);
    }

    /**
     * Employees who are active AND have completed strictly more than 5 years
     * with the organization must be highlighted in green.
     */
    public function isHighlighted(?CarbonInterface $asOf = null): bool
    {
        if (! $this->is_active) {
            return false;
        }

        $referenceDate = ($asOf ?? now())->copy()->startOfDay();
        $fiveYearAnniversary = $this->joined_at->copy()->startOfDay()->addYears(5);

        return $fiveYearAnniversary->lessThan($referenceDate);
    }
}
