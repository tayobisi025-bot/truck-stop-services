# Truck Stop Services

Facility management platform for truck stop operations handling fuel sales, parking coordination, driver amenities, and maintenance services.

Fuel sales record transactions with fuel type, volume, pricing, and payment methods. Parking spots track occupancy with check-in/check-out timestamps and hourly rate calculations. Driver amenities cover shower facilities, restaurants, lounges, and other services with usage tracking. Maintenance requests connect drivers with on-site repair services including oil changes, tire work, and vehicle inspections.

Parking management implements occupancy validation - spots must be unoccupied for check-in and occupied for check-out. Amenity tracking uses conditional increments based on service type (shower/meal/lounge), maintaining cumulative counts per driver. The default-to pattern initializes new driver records automatically on first amenity use.

Maintenance workflows progress from pending submission through completion with timestamp tracking at each stage. Fuel transactions calculate totals automatically (volume × price-per-unit) to ensure accurate billing. All operations use stacks-block-height for consistent timestamping across service categories.
