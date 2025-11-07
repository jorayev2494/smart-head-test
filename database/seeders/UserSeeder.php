<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class UserSeeder extends Seeder
{
    private array $userData = [
        [
            'name' => 'Admin',
            'email' => 'admin@gmail.com',
            'password' => 'Test12345_',
        ],
        [
            'name' => 'Manager',
            'email' => 'manager@gmail.com',
            'password' => 'Test12345_',
        ],
        [
            'name' => 'Manager 2',
            'email' => 'manager2@gmail.com',
            'password' => 'Test12345_',
        ],
    ];

    public function run(): void
    {
        foreach ($this->userData as $user) {
            User::factory()->create($user);
        }
    }
}
