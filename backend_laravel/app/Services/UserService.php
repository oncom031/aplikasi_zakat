<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class UserService
{
    /**
     * Get paginated users with optional search/filtering
     */
    public function getUsers(array $filters = [], int $perPage = 20): LengthAwarePaginator
    {
        $query = User::query();

        // Search by name, email, or phone
        if (!empty($filters['search'])) {
            $search = $filters['search'];
            $query->where(function ($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        // Filter by role
        if (!empty($filters['role'])) {
            $query->where('role', $filters['role']);
        }

        // Filter by active status
        if (isset($filters['is_active']) && $filters['is_active'] !== '') {
            $query->where('is_active', (bool)$filters['is_active']);
        }

        return $query->paginate($perPage);
    }

    /**
     * Get user by ID
     */
    public function getUserById(int $id): ?User
    {
        return User::find($id);
    }

    /**
     * Create a new user
     */
    public function createUser(array $data): User
    {
        return User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'password' => Hash::make($data['password']),
            'phone' => $data['phone'] ?? null,
            'role' => $data['role'] ?? 'user',
            'is_active' => $data['is_active'] ?? true,
        ]);
    }

    /**
     * Update an existing user
     */
    public function updateUser(int $id, array $data): User
    {
        $user = User::findOrFail($id);

        $updateData = [
            'name' => $data['name'],
            'email' => $data['email'],
            'phone' => $data['phone'] ?? null,
            'role' => $data['role'] ?? $user->role,
        ];

        // Only update active status if it's passed
        if (isset($data['is_active'])) {
            $updateData['is_active'] = (bool)$data['is_active'];
        }

        // Update password if provided
        if (!empty($data['password'])) {
            $updateData['password'] = Hash::make($data['password']);
        }

        $user->update($updateData);

        return $user;
    }

    /**
     * Delete a user (cannot delete self)
     */
    public function deleteUser(int $id, int $currentUserId): bool
    {
        if ($id === $currentUserId) {
            throw ValidationException::withMessages([
                'user' => ['Anda tidak dapat menghapus akun Anda sendiri.'],
            ]);
        }

        $user = User::find($id);
        if (!$user) {
            return false;
        }

        return $user->delete();
    }

    /**
     * Toggle active status of a user (cannot deactivate self)
     */
    public function toggleUserActive(int $id, int $currentUserId): User
    {
        if ($id === $currentUserId) {
            throw ValidationException::withMessages([
                'user' => ['Anda tidak dapat menonaktifkan akun Anda sendiri.'],
            ]);
        }

        $user = User::findOrFail($id);
        $user->update([
            'is_active' => !$user->is_active
        ]);

        return $user;
    }
}
