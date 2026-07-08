<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    /**
     * Attempt to authenticate user and create token
     *
     * @param array $credentials
     * @return array
     * @throws ValidationException
     */
    public function login(array $credentials): array
    {
        $user = User::where('email', $credentials['email'])->first();

        if (!$user || !Hash::check($credentials['password'], $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Email atau password salah'],
            ]);
        }

        if (!$user->isActive()) {
            throw ValidationException::withMessages([
                'email' => ['Akun Anda tidak aktif. Silakan hubungi administrator'],
            ]);
        }

        // Delete old tokens for this device
        $deviceName = $credentials['device_name'] ?? 'mobile-app';
        $user->tokens()->where('name', $deviceName)->delete();

        // Create new token
        $token = $user->createToken($deviceName)->plainTextToken;

        return [
            'user' => $user,
            'token' => $token,
        ];
    }

    /**
     * Logout user by deleting current token
     *
     * @param User $user
     * @return bool
     */
    public function logout(User $user): bool
    {
        // Delete current access token
        $user->currentAccessToken()->delete();
        
        return true;
    }

    /**
     * Logout from all devices
     *
     * @param User $user
     * @return bool
     */
    public function logoutAll(User $user): bool
    {
        // Delete all tokens
        $user->tokens()->delete();
        
        return true;
    }

    /**
     * Get authenticated user profile
     *
     * @param User $user
     * @return User
     */
    public function profile(User $user): User
    {
        return $user->load('tokens');
    }

    /**
     * Refresh token
     *
     * @param User $user
     * @param string $deviceName
     * @return string
     */
    public function refreshToken(User $user, string $deviceName = 'mobile-app'): string
    {
        // Delete current token
        $user->currentAccessToken()->delete();
        
        // Create new token
        return $user->createToken($deviceName)->plainTextToken;
    }
}
