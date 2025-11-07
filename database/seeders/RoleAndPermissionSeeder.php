<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\Models\Role;

class RoleAndPermissionSeeder extends Seeder
{
    public const ADMIN = 'admin';

    public const MANAGER = 'manager';

    private const ROLES = [
        self::ADMIN,
        self::MANAGER,
    ];

    private const MODEL_PERMISSIONS = [
        'Manager' => [
            'index' => [self::ADMIN],
            'create' => [self::ADMIN],
            'show' => [self::ADMIN],
            'update' => [self::ADMIN],
            'delete' => [self::ADMIN],
        ],
        'Customer' => [
            'index' => [self::ADMIN, self::MANAGER],
            'create' => [self::ADMIN, self::MANAGER],
            'show' => [self::ADMIN, self::MANAGER],
            'update' => [self::ADMIN, self::MANAGER],
            'delete' => [self::ADMIN, self::MANAGER],
        ],
        'Ticket' => [
            'index' => [self::ADMIN, self::MANAGER],
            'create' => [self::ADMIN, self::MANAGER],
            'show' => [self::ADMIN, self::MANAGER],
            'update' => [self::ADMIN, self::MANAGER],
            'delete' => [self::ADMIN, self::MANAGER],
        ],
    ];

    public function run(): void
    {
        foreach (self::ROLES as $role) {
            Role::create(['name' => $role]);
        }

        foreach (self::MODEL_PERMISSIONS as $modelName => $permissions) {
            foreach ($permissions as $actionName => $roles) {
                Permission::create([
                    'name' => $this->makePermissionName($modelName, $actionName),
                ])->assignRole($roles);
            }
        }
    }

    private function makePermissionName(string $modelName, string $actionName): string
    {
        return sprintf('%s %s', $modelName, $actionName);
    }
}
