<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class UserSeeder extends Seeder
{
    private const USER_DATA = [
        [
            'attributes' => [
                'name' => 'Admin',
                'email' => 'admin@gmail.com',
            ],
            'roles' => [
                RoleAndPermissionSeeder::ADMIN,
            ],
        ],
        [
            'attributes' => [
                'name' => 'Manager',
                'email' => 'manager@gmail.com',
            ],
            'roles' => [
                RoleAndPermissionSeeder::MANAGER,
            ],
        ],
        [
            'attributes' => [
                'name' => 'Manager 2',
                'email' => 'manager2@gmail.com',
            ],
            'roles' => [
                RoleAndPermissionSeeder::MANAGER,
            ],
        ],
    ];

    public function run(): void
    {
        foreach (self::USER_DATA as ['attributes' => $attributes, 'roles' => $roles]) {
            User::factory()->create($attributes)->assignRole($roles);
        }
    }
}
