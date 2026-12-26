<?php

namespace App\Http\Controllers\Api\V1;

use App\Models\AiAnalysisLog;
use App\Models\Property;
use App\Models\User;
use App\Models\ViewingRequest;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AdminController extends BaseApiController
{
    public function dashboard(): JsonResponse
    {
        $stats = [
            'total_properties' => Property::count(),
            'available_properties' => Property::where('status', 'available')->count(),
            'rented_properties' => Property::where('status', 'rented')->count(),
            'total_users' => User::count(),
            'renters_count' => User::where('role', 'renter')->count(),
            'landlords_count' => User::where('role', 'landlord')->count(),
            'total_viewings' => ViewingRequest::count(),
            'pending_viewings' => ViewingRequest::where('status', 'pending')->count(),
            'confirmed_viewings' => ViewingRequest::where('status', 'confirmed')->count(),
            'ai_queries_processed' => AiAnalysisLog::count(),
            'average_rental_price' => round(Property::available()->avg('price_per_month') ?? 0, 2),
        ];

        $recentProperties = Property::with(['landlord', 'images'])->latest()->take(5)->get();
        $recentViewings = ViewingRequest::with(['user', 'property', 'landlord'])->latest()->take(5)->get();

        return $this->sendResponse([
            'stats' => $stats,
            'recent_properties' => $recentProperties,
            'recent_viewings' => $recentViewings,
        ]);
    }

    public function users(Request $request): JsonResponse
    {
        $query = User::with('landlordProfile');

        if ($request->filled('role')) {
            $query->where('role', $request->role);
        }

        if ($request->filled('search')) {
            $s = $request->search;
            $query->where(function ($q) use ($s) {
                $q->where('name', 'like', "%{$s}%")->orWhere('email', 'like', "%{$s}%");
            });
        }

        $users = $query->latest()->paginate(20);
        return $this->sendResponse($users);
    }

    public function properties(Request $request): JsonResponse
    {
        $properties = Property::with(['landlord', 'images'])->latest()->paginate(50);
        return $this->sendResponse($properties);
    }

    public function toggleUserStatus(Request $request, int $id): JsonResponse
    {
        $user = User::findOrFail($id);

        if ($user->isAdmin() || $user->id === $request->user()->id) {
            return $this->sendError('Admin accounts cannot be suspended.', [], 403);
        }

        if ($request->has('is_active')) {
            $user->is_active = $request->boolean('is_active');
        } else {
            $user->is_active = !$user->is_active;
        }
        $user->save();

        if (!$user->is_active) {
            $user->tokens()->delete();
        }

        return $this->sendResponse(
            $user->fresh(),
            $user->is_active ? 'User activated successfully' : 'User suspended successfully'
        );
    }

    public function updatePropertyStatus(Request $request, int $id): JsonResponse
    {
        $property = Property::findOrFail($id);

        if ($request->has('status')) {
            $property->status = $request->status;
        }

        if ($request->has('is_featured')) {
            $property->is_featured = $request->boolean('is_featured');
        } else if (!$request->has('status')) {
            $property->is_featured = !$property->is_featured;
        }

        $property->save();

        return $this->sendResponse($property->fresh(['landlord', 'images']), 'Property status updated');
    }
}
