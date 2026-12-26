<?php

namespace Tests\Feature;

use App\Models\Property;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AdminAndLandlordPermissionsTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_can_suspend_and_activate_user_on_web(): void
    {
        $admin = User::factory()->create(['role' => 'admin', 'is_active' => true]);
        $renter = User::factory()->create(['role' => 'renter', 'is_active' => true]);

        $this->actingAs($admin)
            ->post(route('admin.users.toggle', $renter->id), ['is_active' => 0])
            ->assertRedirect();

        $this->assertFalse($renter->fresh()->is_active);

        $this->actingAs($admin)
            ->post(route('admin.users.toggle', $renter->id), ['is_active' => 1])
            ->assertRedirect();

        $this->assertTrue($renter->fresh()->is_active);
    }

    public function test_admin_can_feature_and_unfeature_property_on_web(): void
    {
        $admin = User::factory()->create(['role' => 'admin', 'is_active' => true]);
        $landlord = User::factory()->create(['role' => 'landlord', 'is_active' => true]);
        $property = Property::create([
            'landlord_id' => $landlord->id,
            'title' => 'Test Room SR',
            'slug' => 'test-room-sr',
            'description' => 'Test desc',
            'property_type' => 'room',
            'price_per_month' => 60,
            'bedrooms' => 1,
            'bathrooms' => 1,
            'city' => 'Siem Reap',
            'khan_district' => 'Wat Bo',
            'street_address' => 'St 20',
            'status' => 'available',
            'is_featured' => false,
        ]);

        $this->actingAs($admin)
            ->post(route('admin.properties.featured', $property->id), ['is_featured' => 1])
            ->assertRedirect();

        $this->assertTrue($property->fresh()->is_featured);

        $this->actingAs($admin)
            ->post(route('admin.properties.featured', $property->id), ['is_featured' => 0])
            ->assertRedirect();

        $this->assertFalse($property->fresh()->is_featured);
    }

    public function test_non_admin_cannot_access_admin_api(): void
    {
        $renter = User::factory()->create(['role' => 'renter', 'is_active' => true]);
        Sanctum::actingAs($renter);

        $this->getJson('/api/v1/admin/users')->assertStatus(403);
    }

    public function test_landlord_can_edit_property_only_once_per_month_via_api(): void
    {
        $landlord = User::factory()->create(['role' => 'landlord', 'is_active' => true]);
        $property = Property::create([
            'landlord_id' => $landlord->id,
            'title' => 'Wat Svay Room',
            'slug' => 'wat-svay-room-test',
            'description' => 'Initial description',
            'property_type' => 'room',
            'price_per_month' => 70,
            'bedrooms' => 1,
            'bathrooms' => 1,
            'city' => 'Siem Reap',
            'khan_district' => 'Svay Dangkum',
            'street_address' => 'Wat Svay',
            'status' => 'available',
        ]);

        Sanctum::actingAs($landlord);

        // First edit succeeds
        $this->putJson("/api/v1/properties/{$property->id}", ['price_per_month' => 75])
            ->assertStatus(200);
        $this->assertEquals(75, (float) $property->fresh()->price_per_month);
        $this->assertNotNull($property->fresh()->last_edited_at);

        // Second edit within 1 month is blocked (429)
        $this->putJson("/api/v1/properties/{$property->id}", ['price_per_month' => 80])
            ->assertStatus(429);

        // After 1 month passes, edit is allowed again
        $property->forceFill(['last_edited_at' => now()->subMonths(2)])->save();
        $this->putJson("/api/v1/properties/{$property->id}", ['price_per_month' => 80])
            ->assertStatus(200);
        $this->assertEquals(80, (float) $property->fresh()->price_per_month);
    }
}
