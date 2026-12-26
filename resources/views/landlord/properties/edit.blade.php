@extends('layouts.app')

@section('content')
<div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
    <div class="flex items-center justify-between pb-6 mb-6 border-b border-slate-200">
        <div>
            <span class="px-2.5 py-0.5 rounded-full text-[10px] font-bold uppercase bg-sky-100 text-sky-800">
                1 Edit / Month Policy • កែប្រែបាន ១ ដង/ខែ
            </span>
            <h1 class="text-2xl font-extrabold text-slate-900 mt-1">Edit Property Listing</h1>
            <p class="text-xs text-slate-500 mt-0.5">{{ $property->title }}</p>
        </div>
        <a href="{{ route('landlord.dashboard') }}" class="px-4 py-2 rounded-xl border border-slate-200 text-xs font-semibold text-slate-600 hover:bg-slate-50">
            &larr; Back to Dashboard
        </a>
    </div>

    @if($errors->any())
        <div class="mb-6 p-4 rounded-xl bg-rose-50 border border-rose-200 text-xs text-rose-700 space-y-1">
            @foreach($errors->all() as $error)
                <div>• {{ $error }}</div>
            @endforeach
        </div>
    @endif

    <form action="{{ route('landlord.properties.update', $property->id) }}" method="POST" class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6 sm:p-8 space-y-6">
        @csrf
        @method('PUT')

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div class="md:col-span-2">
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Property Title</label>
                <input type="text" name="title" value="{{ old('title', $property->title) }}" required
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:ring-2 focus:ring-emerald-500 focus:outline-none">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Price / Month ($)</label>
                <input type="number" step="0.01" name="price_per_month" value="{{ old('price_per_month', $property->price_per_month) }}" required
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Deposit Amount ($)</label>
                <input type="number" step="0.01" name="deposit_amount" value="{{ old('deposit_amount', $property->deposit_amount) }}"
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Property Type</label>
                <select name="property_type" class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
                    @foreach(['room', 'studio', 'apartment', 'condo', 'house'] as $type)
                        <option value="{{ $type }}" {{ old('property_type', $property->property_type) === $type ? 'selected' : '' }}>{{ ucfirst($type) }}</option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Status</label>
                <select name="status" class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
                    <option value="available" {{ old('status', $property->status) === 'available' ? 'selected' : '' }}>Available</option>
                    <option value="rented" {{ old('status', $property->status) === 'rented' ? 'selected' : '' }}>Rented</option>
                    <option value="hidden" {{ old('status', $property->status) === 'hidden' ? 'selected' : '' }}>Hidden</option>
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">District / Commune</label>
                <select name="khan_district" class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
                    @foreach($districts as $dist)
                        <option value="{{ $dist }}" {{ old('khan_district', $property->khan_district) === $dist ? 'selected' : '' }}>{{ $dist }}</option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">City</label>
                <input type="text" name="city" value="{{ old('city', $property->city) }}" required
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div class="md:col-span-2">
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Street Address</label>
                <input type="text" name="street_address" value="{{ old('street_address', $property->street_address) }}" required
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Bedrooms</label>
                <input type="number" name="bedrooms" value="{{ old('bedrooms', $property->bedrooms) }}" min="1" required
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Bathrooms</label>
                <input type="number" name="bathrooms" value="{{ old('bathrooms', $property->bathrooms) }}" min="1" required
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Size (m²)</label>
                <input type="number" step="0.01" name="size_sqm" value="{{ old('size_sqm', $property->size_sqm) }}"
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Furnished Status</label>
                <select name="furnished_status" class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
                    @foreach(['unfurnished', 'semi_furnished', 'fully_furnished'] as $fs)
                        <option value="{{ $fs }}" {{ old('furnished_status', $property->furnished_status) === $fs ? 'selected' : '' }}>{{ ucfirst(str_replace('_', ' ', $fs)) }}</option>
                    @endforeach
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Electricity ($/kWh)</label>
                <input type="number" step="0.01" name="electricity_cost_per_kwh" value="{{ old('electricity_cost_per_kwh', $property->electricity_cost_per_kwh) }}"
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div>
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Water ($/m³)</label>
                <input type="number" step="0.01" name="water_cost_per_m3" value="{{ old('water_cost_per_m3', $property->water_cost_per_m3) }}"
                       class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">
            </div>

            <div class="md:col-span-2">
                <label class="block text-xs font-bold text-slate-700 uppercase mb-1">Description</label>
                <textarea name="description" rows="5" required
                          class="w-full px-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm">{{ old('description', $property->description) }}</textarea>
            </div>

            <div class="md:col-span-2 flex flex-wrap gap-6 text-xs text-slate-700">
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="checkbox" name="wifi_included" value="1" {{ old('wifi_included', $property->wifi_included) ? 'checked' : '' }} class="rounded text-emerald-600">
                    <span>Free Wi-Fi Included</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="checkbox" name="parking_available" value="1" {{ old('parking_available', $property->parking_available) ? 'checked' : '' }} class="rounded text-emerald-600">
                    <span>Parking Available</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer">
                    <input type="checkbox" name="pet_friendly" value="1" {{ old('pet_friendly', $property->pet_friendly) ? 'checked' : '' }} class="rounded text-emerald-600">
                    <span>Pet Friendly</span>
                </label>
            </div>

            <div class="md:col-span-2">
                <label class="block text-xs font-bold text-slate-700 uppercase mb-2">Amenities</label>
                @php $selectedAmenities = old('amenities', $property->amenities->pluck('id')->toArray()); @endphp
                <div class="grid grid-cols-2 sm:grid-cols-3 gap-2">
                    @foreach($amenities as $amenity)
                        <label class="flex items-center gap-2 text-xs text-slate-600 cursor-pointer">
                            <input type="checkbox" name="amenities[]" value="{{ $amenity->id }}" {{ in_array($amenity->id, $selectedAmenities) ? 'checked' : '' }} class="rounded text-emerald-600">
                            <span>{{ $amenity->name }}</span>
                        </label>
                    @endforeach
                </div>
            </div>
        </div>

        <div class="pt-4 border-t border-slate-100 flex items-center justify-between gap-4">
            <p class="text-[11px] text-amber-700">
                Note: After saving, you can edit this property again after 1 month. (បន្ទាប់ពីរក្សាទុក អាចកែប្រែម្តងទៀតបានក្រោយ ១ ខែ)
            </p>
            <button type="submit" class="px-6 py-3 bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs rounded-xl shadow-md transition">
                Save Changes
            </button>
        </div>
    </form>
</div>
@endsection
