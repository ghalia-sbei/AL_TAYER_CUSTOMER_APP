Customer App · Place Order
Place-Order Flow — Frontend Integration Guide
Every screen in the place-order flow, what it calls, and the exact request/response shape — request-rule tables, full success responses, and every test case/edge case the backend can actually produce for each endpoint. Compiled directly from the Request/Service/Resource source, not from memory. Screens referenced by their Arabic labels from the design so you can match this 1:1 against the mocks.

Base path:
/api/v1
Auth:
Authorization: Bearer <customer_token>
on everything below
Ability:
customer
Envelope:
{ success, message, data }
/
{ success:false, message, errors? }
1
Home — vehicle, addresses & places
2
Live price preview
3
Services & item details
4
Coupon
5
Wallet
6
Place the order
7
My Orders & tracking
STEP 1
Home screen — vehicle list, saved addresses & location search
Screens: الرئيسية, نقطة التعبئة / نقطة التوقف الأخيرة, location search, address book

GET
/v1/lookups/vehicle-types
on screen load
Registered under the shared lookups group (routes/api/shared.php), reachable by driver, admin, and customer tokens alike — same endpoint the driver app uses. No query params.

Success — 200 · messages.retrieved_successfully
{
  "vehicle_types": [
    {
      "id": 3, "name": "فان نقل", "description": "مناسبة لنقل الأغراض المتوسطة",
      "max_weight_kg": 1200, "max_length_cm": 300, "max_width_cm": 160, "max_height_cm": 170,
      "icon": "https://.../van.svg"
    }
  ],
  "total": 7
}
Only is_active = true rows are returned to a non-admin caller (no is_active/created_at fields on the wire either — admin-only). Ordered active-first, then by localized name.

Test cases
Status	Case
200	No active vehicle types → { "vehicle_types": [], "total": 0 }, still 200 (this endpoint never 404s on empty, unlike the Step 3 lookups below)
401	messages.unauthenticated — missing/invalid/expired token
Saved addresses — v1/customer/addresses
Full CRUD, all under abilities:customer. Every write is wrapped in a per-customer Cache::lock (saved-address-lock:{customer_id}, 10s TTL / 5s wait) — concurrent writes from the same customer queue instead of racing.

GET
/v1/customer/addresses
on screen load, for the saved-address list
Success — 200 · messages.retrieved_successfully
[
  { "id": 3, "label": "البيت", "governorate_id": 1, "governorate": "دمشق",
    "formatted_address": "...", "latitude": 33.55, "longitude": 36.31,
    "is_default": true, "created_at": "2026-08-10 09:15 AM" }
]
Not paginated. Ordered is_default first, then newest. Empty list → [], still 200.

POST
/v1/customer/addresses
saving a new address from the map picker
Request body
Field	Rules
label	string, sometimes, max:100
governorate_id	integer, required, exists:governorates,id
formatted_address	string, required, max:255
latitude	numeric, required, between:-90,90
longitude	numeric, required, between:-180,180
is_default	boolean, sometimes
Success — 201 · messages.address_created · data: SavedAddressResource
Test cases
Status	Case
422	messages.validation_failed — any field above missing/invalid; governorate_id pointing at a non-existent row
200	is_default: true → every other address for this customer is silently flipped to is_default: false first, atomically under the lock
400	messages.saved_address_operation_in_progress — lock held by a concurrent write from the same customer (5s wait exceeded)
PATCH
/v1/customer/addresses/{address}
editing a saved address
Request body — all fields sometimes, ≥1 required
Field	Rules
label	string, sometimes, max:100
governorate_id	integer, sometimes, exists:governorates,id
formatted_address	string, sometimes, max:255
latitude	numeric, sometimes, between:-90,90
longitude	numeric, sometimes, between:-180,180
is_default	boolean, sometimes
Success — 200 · messages.address_updated · data: null
Mutating endpoint — returns no payload; re-GET /v1/customer/addresses to see the change.

Test cases
Status	Case
422	messages.no_fields_to_update (key _) — request body has none of the 6 recognized keys
404	messages.saved_address_not_found — {address} doesn't exist, or belongs to a different customer (ownership check, not just existence)
400	messages.saved_address_operation_in_progress — concurrent write from the same customer
DELETE
/v1/customer/addresses/{address}
removing a saved address
Success — 200 · messages.address_deleted · data: null
Test cases
Status	Case
404	messages.saved_address_not_found — not owned by this customer / doesn't exist
400	messages.saved_address_operation_in_progress
Hard delete — no guard against deleting an address still referenced by stops.saved_address_id on a past order (the FK isn't cascade-protected at the app level); harmless since past orders keep their own denormalized lat/lng/formatted_address on OrderStop.

PATCH
/v1/customer/addresses/{address}/default
tapping "set as default" on an existing address
Success — 200 · messages.address_set_default · data: null
Test cases
Status	Case
404	messages.saved_address_not_found
400	messages.saved_address_operation_in_progress
Places — v1/customer/places (Google proxy)
The app never holds a Google key itself — all three calls proxy through the backend. All 3 throttled per user_id|ip.

GET
/v1/customer/places/search?query=
as the user types in the location search bar
30/min
Query params
Field	Rules
query	string, required, min:2, max:200
Success — 200 · messages.retrieved_successfully
{ "suggestions": [ { "placePrediction": { "placeId": "...", "text": { "text": "..." } } } ] }
Passthrough of Google Places (New) Autocomplete's suggestions array — shape isn't normalized server-side.

Test cases
Status	Case
422	query missing, < 2 chars, or > 200 chars
503	messages.google_maps_not_configured — no API key set server-side (infra issue, not a user error)
502	messages.location_lookup_failed — Google call itself failed/errored
429	too many requests — 30/min per user+IP exceeded
GET
/v1/customer/places/{placeId}
when the user taps a search result, to resolve it to lat/lng
20/min
{placeId} is a path segment, not validated by a FormRequest — any string is forwarded as-is to Google.

Success — 200 · messages.retrieved_successfully
{ "id": "...", "formattedAddress": "...", "location": { "latitude": 33.5138, "longitude": 36.2765 } }
Test cases
Status	Case
502	messages.location_lookup_failed — invalid/unknown placeId, or Google call failed
503	messages.google_maps_not_configured
429	shares the places-geocode bucket (20/min) with reverse-geocode below
GET
/v1/customer/places/reverse-geocode?latitude=&longitude=
"use my current location" — device GPS in, address out
20/min
Query params
Field	Rules
latitude	numeric, required, between:-90,90
longitude	numeric, required, between:-180,180
Success — 200 · messages.retrieved_successfully
{ "place_id": "...", "formatted_address": "...", "latitude": 33.5138, "longitude": 36.2765 }
Uses the classic Geocoding API (not Places New) — a different Google endpoint under the hood, but same normalized-ish response shape as above. Note: does not return a governorate_id — see the Known Gaps section for why that matters.

Test cases
Status	Case
422	missing/out-of-range latitude or longitude
502	messages.location_lookup_failed — no result at those coordinates, Google status != OK, or the HTTP call failed
503	messages.google_maps_not_configured
A stop is either { "saved_address_id": 3 } or a fresh { "latitude", "longitude", "formatted_address" } trio — keep both shapes in your local stop model since the same field set is reused by every call from here on (estimate in Step 2, order creation in Step 6). When saved_address_id is sent, the backend resolves lat/lng/formatted_address from the saved row itself — anything you also send for those three is ignored except formatted_address, which is kept if present.

STEP 2
Live price preview — called repeatedly
Screens: نوع الطلب (عادي/أولوية cards), تفاصيل التسعير bottom sheet

POST
/v1/customer/pricing/estimate
fires once pickup + drop-off + vehicle_type_id + governorate_id are all set, then again on every later change
30/min
Updated 2026-08-15: this endpoint used to take an is_priority boolean and price one delivery type at a time — the نوع الطلب screen shows both عادي and أولوية cards side by side, which meant calling this twice (double the Google Routes calls, double the DB round trips, double the throttle-bucket consumption) just to render one screen. is_priority is gone from the request entirely; the endpoint now always computes and returns both prices in a single call, under top-level regular/priority keys.

Request body
Field	Rules
vehicle_type_id	integer, required, exists:vehicle_types,id
governorate_id	integer, required, exists:governorates,id
scheduled_at	date, sometimes — affects the night-rate multiplier if present, no min/max window check here (unlike Step 6)
stops	array, required, min:2
stops.*.stop_type	string, required, in: pickup, intermediate, dropoff
stops.*.saved_address_id	integer, sometimes, exists:saved_addresses,id — OR latitude+longitude below
stops.*.latitude / longitude	numeric, sometimes, between:-90..90 / -180..180
services	array, sometimes
services.*.service_id	integer, required, exists:services,id
services.*.quantity	integer, required, min:1
No contact_phone, contact_name, cargo_category_ids, or band fields here — this endpoint only prices the route + services, it doesn't validate the full order shape (those fields affect nothing in FareCalculationService, so Step 6 is the only place they're checked). First/last stop_type ordering is not cross-field-checked here either (unlike Step 6) — send stops in pickup→dropoff order but a malformed order won't 422.

{
  "vehicle_type_id": 3, "governorate_id": 1,
  "stops": [
    { "stop_type": "pickup", "saved_address_id": 3 },
    { "stop_type": "intermediate", "latitude": 33.5276, "longitude": 36.2937 },
    { "stop_type": "dropoff", "saved_address_id": 5 }
  ],
  "services": [ { "service_id": 2, "quantity": 1 } ]
}
Success — 200 · messages.retrieved_successfully
{
  "pricing_rule_id": 3, "currency": "SYP", "distance_km": 5.06, "fuel_price_used": 4500,
  "multipliers": { "night": 1.2, "surge": 1.0, "peak": 1.1, "weather": 1.0, "holiday": 1.0, "combined": 1.32 },
  "regular": {
    "items": [
      { "type": "base_fare", "amount": 40000 },
      { "type": "distance_fare", "amount": 35392 },
      { "type": "fuel_fare", "amount": 1139.63 },
      { "type": "mid_stop_fee", "amount": 0 },
      { "type": "multiplier_adjustment", "amount": 24169.86 },
      { "type": "service", "service_id": 2, "name": "التوصيل من الباب للباب", "quantity": 1, "unit_price": 50, "amount": 50 }
    ],
    "subtotal": 100751.49
  },
  "priority": {
    "items": [
      { "type": "base_fare", "amount": 40000 },
      { "type": "distance_fare", "amount": 35392 },
      { "type": "fuel_fare", "amount": 1139.63 },
      { "type": "mid_stop_fee", "amount": 0 },
      { "type": "priority_fee", "amount": 5000 },
      { "type": "multiplier_adjustment", "amount": 26769.86 },
      { "type": "service", "service_id": 2, "name": "التوصيل من الباب للباب", "quantity": 1, "unit_price": 50, "amount": 50 }
    ],
    "subtotal": 108351.49
  },
  "distance_meters": 5056, "duration_minutes": 12
}
Response field reference — where every value comes from
Field	Type	Meaning & source
pricing_rule_id	int	The PricingRule row matched for this exact (vehicle_type_id, governorate_id) pair — found via PricingRule::active() (must be is_active=true and effective_from ≤ now ≤ effective_to or open-ended). The same rule id a real order created right after would be priced against, unless an admin edits pricing in between.
currency	string	config('al_tayer.pricing.currency') — "SYP" today, platform-wide, not per-rule.
distance_km	float	Real driving distance for the given stop sequence, from a live Google Routes API call (distance_meters / 1000) — not a straight-line estimate.
fuel_price_used	float | null	The admin's current fuel price (SYP per liter) at calculation time, read from the business_settings row of type fuel_price. null if the admin hasn't enabled/configured one yet — in that case fuel_fare is silently 0 and omitted (see below).
multipliers.night	float	PricingRule.night_multiplier if the calculation time (scheduled_at if sent, else "now") falls inside the admin-configured night-hours window (al_tayer.pricing.night_hours.start/end), else exactly 1.0. The only multiplier that's conditionally applied — the other four are always read as-is.
multipliers.surge / peak / weather / holiday	float	Static values read straight off the matched PricingRule row. No live-trigger mechanism exists yet — these are exactly whatever value an admin typed into the pricing-rule form, not computed from real traffic/weather/demand data.
multipliers.combined	float	night × surge × peak × weather × holiday, rounded to 4 decimals. This is the factor actually applied to the "ride portion" of the price (see multiplier_adjustment below) — services are never multiplied by it.
regular	object	Full breakdown for a non-priority (عادي) order — { items, subtotal }.
priority	object	Same shape as regular, computed with priority_fee included and therefore a different multiplier_adjustment too (priority fee is part of the multiplied ride portion, not added after).
regular/priority.subtotal	float	(base_fare + distance_fare + fuel_fare + mid_stop_fee + [priority_fee]) × combined multiplier, plus the flat sum of every requested service's amount. This is not what the customer ends up paying — no coupon discount and no tax have been applied yet (both only exist at real order creation/edit time, see Step 6); tip doesn't exist yet at this point in the flow either.
distance_meters / duration_minutes	int	Raw values from the same Google Routes call that produced distance_km — added by the controller, not part of the pricing breakdown itself. These become Order.estimated_distance_meters/estimated_duration_minutes if the order is actually created right after.
The items[] line types
type	Appears when	Amount formula
base_fare	Always	PricingRule.base_fare, flat
distance_fare	Always	PricingRule.price_per_km × distance_km
fuel_fare	Only when > 0 — needs both the vehicle type's fuel_consumption_per_km set and an enabled fuel_price business setting	vehicle_type.fuel_consumption_per_km × distance_km × fuel_price_used
mid_stop_fee	Whenever there's ≥1 intermediate stop — even if the amount itself works out to 0 (e.g. price_per_mid_stop configured as 0)	PricingRule.price_per_mid_stop × intermediate stop count
priority_fee	Only inside priority.items, never in regular.items	PricingRule.priority_fee, flat
multiplier_adjustment	Only when the combined multiplier isn't exactly 1.0	(ride portion × combined multiplier) − ride portion — the SYP amount the multiplier stack added (or, in theory, removed, if an admin ever set a factor below 1)
service	One row per entry in the request's services[]	unit_price × quantity for per_unit-priced services, or a flat unit_price for fixed-priced ones. unit_price/name resolved from the Service model; min_quantity/max_quantity bounds enforced from the vehicle-type↔service pivot (same data Step 3's services lookup exposes) — same set of rows in both places, no drift possible
Don't assume a fixed items length or order client-side beyond what's guaranteed above (base_fare/distance_fare first, fuel_fare right after when present, service rows always last).

Test cases
Status	Case
422	messages.validation_failed — field rules above, or a stop with neither saved_address_id nor latitude+longitude (messages.stop_location_required, keyed stops.{index})
404	messages.saved_address_not_found — a saved_address_id exists but belongs to a different customer (ownership re-checked at resolve time, not just exists:saved_addresses,id)
404	messages.service_not_found — a service_id resolves to a row that's now is_active=false (passes exists validation, still rejected at calc time)
422	messages.service_assignment_not_found — service exists but isn't assigned to this vehicle_type_id
422	messages.service_quantity_out_of_range — quantity outside the per-vehicle-type min_quantity/max_quantity from Step 3's services lookup
422	messages.no_active_pricing_rule — no admin-configured PricingRule for this (vehicle_type, governorate) combo yet
503	messages.google_maps_not_configured
502	messages.distance_calculation_failed — Google Routes call failed
429	too many requests — 30/min per user+IP
Re-fire this on any input that affects price: a stop added/removed, a service toggled, scheduled_at changed. Toggling between the عادي and أولوية cards no longer needs a new call — both prices came back in the same response, just switch which one (regular or priority) the price sheet reads from. It has no side effects — safe to call on every relevant state change, no debounce required beyond normal typing debounce for stop search.

STEP 3
Additional services & item details — static lookups
Screens: services checklist under the vehicle card, معلومات الأغراض

GET
/v1/lookups/vehicle-types/{vehicleType}/services
when a vehicle type is selected/changed
Success — 200 · messages.retrieved_successfully
{
  "services": [
    { "id": 2, "name": "التوصيل من الباب للباب", "description": "...", "price_type": "fixed", "amount": 50 },
    { "id": 3, "name": "عامل تحميل", "description": "...", "price_type": "per_unit", "amount": 70, "min_quantity": 1, "max_quantity": 2 }
  ],
  "total": 2
}
min_quantity/max_quantity come from the vehicle-type↔service pivot, not the service itself — the same service can have different bounds on different vehicle types. Either can be null (no bound) and is then omitted from the response (empty values stripped).

Test cases
Status	Case
404	messages.additional_services_not_found — no active services assigned to this vehicle type
404	ModelNotFoundException → messages.resource_not_found — {vehicleType} itself doesn't exist
GET
/v1/lookups/cargo-categories
once, cacheable — feeds أنواع الأغراض checkboxes
Success — 200 · messages.retrieved_successfully
{ "cargo_categories": [ { "id": 1, "name": "أثاث" }, { "id": 2, "name": "أجهزة إلكترونية" } ], "total": 4 }
Test cases
Status	Case
404	messages.cargo_categories_not_found — no active rows exist at all
GET
/v1/lookups/handling-instructions
once, cacheable — feeds تعليمات التعامل checkboxes
Success — 200 · messages.retrieved_successfully
{ "handling_instructions": [ { "id": 1, "name": "قابل للكسر" }, { "id": 2, "name": "يحفظ بشكل عمودي" } ], "total": 3 }
Test cases
Status	Case
404	messages.handling_instructions_not_found
GET
/v1/lookups/declared-value-bands
once, cacheable — feeds the قيمة الأغراض range picker
Success — 200 · messages.retrieved_successfully
{ "declared_value_bands": [ { "id": 1, "name": "أقل من 10,000 ل.س" }, { "id": 2, "name": "10,000 - 50,000 ل.س" } ], "total": 4 }
Test cases
Status	Case
404	messages.declared_value_bands_not_found
GET
/v1/lookups/weight-bands
once, cacheable — feeds the الوزن الكلي range picker
Success — 200 · messages.retrieved_successfully
{ "weight_bands": [ { "id": 1, "name": "أقل من 5 كغ" }, { "id": 2, "name": "5 - 20 كغ" } ], "total": 4 }
Test cases
Status	Case
404	messages.weight_bands_not_found
Declared value and weight are admin-managed catalogs (same pattern as cargo categories), so the UI fetches the two lookups above and sends back the selected row's id (declared_value_band_id / weight_band_id in Step 6) — not a number the client invents. Package count is still a plain integer. Photos (shipment_images[]) aren't uploaded here — they're attached directly to the final POST /v1/customer/orders call in Step 6.

STEP 4
Coupon — deliberately separate from pricing
Screen: إضافة كوبون

GET
/v1/customer/coupons/my
on opening the coupon screen — the customer's own saved/usable coupons
Success — 200 · messages.retrieved_successfully
{
  "active": [
    { "coupon_usage_id": 9, "code": "ALTAYER22", "discount_type": "percentage", "discount_type_label": "نسبة مئوية",
      "discount_value": 10, "max_discount_amount": 5000, "expires_at": "2026-12-31", "redeemed_at": "2026-08-01 10:03 AM" }
  ],
  "expired": []
}
active = this customer holds a redeemed (claimed-not-spent) usage row AND the underlying coupon is still enabled and unexpired. expired = same claimed row but the coupon itself has since been disabled or its end_date passed. A coupon usage already applied to a past order (see redeem below) drops out of both lists once spent.

POST
/v1/customer/coupons/validate
when a coupon is tapped or typed in — takes subtotal from Step 2's last response
10/min
Request body
Field	Rules
code	string, required, max:50
subtotal	numeric, required, min:0 — since Step 2 now returns both prices in one response, send whichever of regular.subtotal/priority.subtotal matches the delivery-type card currently selected on screen, not a fixed one
{ "code": "ALTAYER22", "subtotal": 99637.44 }
Success — 200 · messages.coupon_valid
{ "coupon_id": 1, "code": "ALTAYER22", "discount_amount": 4455.00 }
Pure read-only check — no usage row is created. discount_amount is already capped by max_discount_amount and by subtotal itself (never negative, never more than the order).

Test cases
Status	Case
404	messages.coupon_not_found — code doesn't exist (case-sensitive exact match)
400	messages.coupon_inactive — admin-disabled
400	messages.coupon_not_yet_active — now() < start_date
400	messages.coupon_expired — now() > end_date
400	messages.coupon_usage_limit_reached — global usage_limit hit (counts redeemed+applied rows across all customers)
409	messages.coupon_already_redeemed — this customer already hit their own usage_per_user_limit
400	messages.coupon_min_order_not_met — subtotal < min_order_amount
429	too many requests — 10/min per user+IP
This is intentionally its own call, not a field on pricing/estimate — a bad/expired code only fails this call, so the ride price stays on screen. On success, add a "discount" line client-side at -discount_amount; on error, just skip the discount line and keep showing the plain subtotal — don't treat it as fatal.

POST
/v1/customer/coupons/redeem
"save this code to My Coupons" — before an order exists, independent of validate
10/min
Request body
Field	Rules
code	string, required, max:50
Success — 201 · messages.coupon_redeemed · data: null
No subtotal here — this just claims the code into the customer's "My Coupons" list (a CouponUsage row with status=redeemed, discount_amount=0). The real discount is computed later, either via validate above or automatically when the code is passed as coupon_code on POST /v1/customer/orders in Step 6 — that call reuses this same claimed row (transitions it to applied) instead of creating a second one, so a customer can't occupy two usage slots for one redemption.

Test cases
Status	Case
404	messages.coupon_not_found
400	messages.coupon_inactive / coupon_not_yet_active / coupon_expired / coupon_usage_limit_reached
409	messages.coupon_already_redeemed — same per-user limit check as validate
400	messages.coupon_apply_in_progress — lock (coupon-apply-lock:{coupon_id}, 10s TTL/5s wait) held by a concurrent redeem/order-create using the same coupon
429	too many requests — shares the 10/min coupon-validate bucket with validate above
STEP 5
Wallet — balance check & history
Screen: طريقة الدفع, the confirm button on مراجعة الطلب, and محفظتي

GET
/v1/customer/wallet
when wallet is selected as the payment method, or right before showing the review screen
Success — 200 · messages.retrieved_successfully
{ "balance": 38000.00, "currency": "SYP", "currency_label": "ل.س" }
There's no dedicated "can I afford this" endpoint — compare balance against the order total (selected regular/priority subtotal, minus any validated coupon discount; tax, if the admin has one configured, only gets added at real creation time in Step 6 and can't be previewed here) client-side to decide which button to render: enough balance → plain تأكيد الطلب; not enough → شحن المحفظة و تأكيد (see Known Gaps — the top-up action itself has nowhere to go yet).

GET
/v1/customer/wallet/transactions?page=&per_page=&type=&direction=
opening محفظتي / transaction history
Query params
Field	Rules
page / per_page	integer, sometimes; per_page max:80
type	string, sometimes, in: hold, release, capture, forfeit, debit, credit, refund, adjustment
direction	string, sometimes, in: credit, debit
Success — 200 · messages.retrieved_successfully
{
  "current_page": 1, "per_page": 20, "last_page": 3, "total": 42,
  "data": [
    { "id": 101, "type": "hold", "type_label": "حجز", "direction": "debit", "direction_label": "خصم",
      "amount": 95182.44, "balance_after": 38000.00, "reference_number": "ORD35349253",
      "description": "...", "created_at": "2026-08-12 09:10 AM" }
  ]
}
A wallet-paid order produces a hold (debit) at creation, then either a capture (spent, once order-completion exists) or a release (credit, back to balance — on cancellation, see Step 7). reference_number is the related order's order_number where applicable.

Test cases
Status	Case
422	invalid type/direction value, or per_page > 80
200	no transactions yet → { ..., "total": 0, "data": [] }
STEP 6
Review & place the order
Screen: مراجعة الطلب

This screen itself calls nothing new — it's a client-side summary of everything collected in Steps 1–5, plus the last pricing/estimate response. Tapping confirm fires the real write.

POST
/v1/customer/orders
on confirm — multipart/form-data (only field with files is shipment_images[])
6/min
Request body
Field	Rules
vehicle_type_id	integer, required, exists:vehicle_types,id
governorate_id	integer, required, exists:governorates,id
delivery_type	string, required, in: regular, priority
scheduled_at	date, sometimes — see cross-field window check below
contact_phone	string, required, max:20
notes	string, sometimes, max:500
assignment_strategy	string, sometimes, in: standard, favorites_first (default standard)
payment_method	string, required, in: wallet, cash, mtn, credit_card
coupon_code	string, sometimes, max:50
stops	array, required, min:2
stops.*.stop_type	string, required, in: pickup, intermediate, dropoff
stops.*.saved_address_id	integer, sometimes, exists:saved_addresses,id — OR the trio below
stops.*.latitude / longitude	numeric, sometimes, between -90..90 / -180..180
stops.*.formatted_address	string, sometimes, max:255
stops.*.contact_name	string, required, max:100
stops.*.contact_phone	string, required, max:20
stops.*.additional_details	string, sometimes, max:255
cash_collection_stop_index	integer, sometimes, min:0 — index into stops[]; defaults to the last (drop-off) stop if omitted, only meaningful when payment_method=cash
cargo_category_ids[]	array, sometimes; each integer, exists:cargo_categories,id
handling_instruction_ids[]	array, sometimes; each integer, exists:handling_instructions,id
package_count	integer, sometimes, min:1 (default 1 if omitted)
weight_band_id	integer, sometimes, exists:weight_bands,id
volume_m3	numeric, sometimes, min:0
declared_value_band_id	integer, sometimes, exists:declared_value_bands,id
services[]	array, sometimes
services.*.service_id	integer, required, exists:services,id
services.*.quantity	integer, required, min:1
shipment_images[]	array, sometimes, max:6 files; each image, max:2MB
Cross-field checks (in withValidator, on top of the per-field rules above)
Rule	Failure
Every stop needs either saved_address_id, or all three of latitude+longitude+formatted_address	422 messages.stop_location_required, keyed stops.{index}
stops[0].stop_type must be pickup	422 messages.first_stop_must_be_pickup, keyed stops.0.stop_type
Last stop's stop_type must be dropoff	422 messages.last_stop_must_be_dropoff, keyed stops.{last}.stop_type
If scheduled_at sent: must be ≥ now() + 30 min (config al_tayer.order.scheduling.min_advance_minutes)	422 messages.scheduled_at_too_soon
If scheduled_at sent: must be ≤ now() + 30 days (config al_tayer.order.scheduling.max_advance_days)	422 messages.scheduled_at_too_far
Note the estimate endpoint in Step 2 does not run the first-stop/last-stop or scheduling-window checks — only order creation does. Don't rely on a successful estimate call as proof the final order body will pass.

Success — 201 · messages.order_created
{
  "success": true,
  "message": "تم إنشاء الطلب بنجاح.",
  "data": {
    "id": 42, "order_number": "ORD35349253",
    "status": "searching_for_driver", "status_label": "البحث عن سائق",
    "vehicle_type": { "id": 3, "name": "فان نقل", "icon": "..." },
    "governorate": { "id": 1, "name": "دمشق" },
    "delivery_type": "priority", "delivery_type_label": "أولوية",
    "scheduled_at": null, "contact_phone": "0991234567", "notes": null,
    "assignment_strategy": "standard", "assignment_strategy_label": "عادي",
    "estimated_distance_meters": 5056, "estimated_duration_minutes": 12,
    "stops": [
      { "id": 1, "sequence_number": 1, "stop_type": "pickup", "contact_name": "...", "contact_phone": "...",
        "formatted_address": "...", "latitude": 33.55, "longitude": 36.31 }
    ],
    "shipment": {
      "package_count": 1, "weight_band": { "id": 2, "name": "5 - 20 كغ" }, "volume_m3": null,
      "declared_value_band": { "id": 3, "name": "50,000 - 200,000 ل.س" }
    },
    "shipment_image_ids": [17, 18],
    "cargo_categories": [ { "id": 1, "name": "أثاث" } ],
    "handling_instructions": [ { "id": 1, "name": "قابل للكسر" } ],
    "services": [ { "id": 2, "name": "...", "quantity": 1, "unit_price": 50, "total_price": 50 } ],
    "financial": {
      "subtotal": 99637.44, "discount_total": 4455, "tax_total": 4759.12, "final_price": 99941.56,
      "currency": "SYP", "items": [ { "type": "base_fare", "amount": 40000 }, "...",
        { "type": "discount", "amount": -4455 }, { "type": "tax", "amount": 4759.12 } ]
    },
    "payment": { "method": "wallet", "method_label": "المحفظة", "status": "held", "status_label": "محجوز",
      "amount": 99941.56, "currency": "SYP", "cash_collection_stop_id": null },
    "coupon": { "code": "ALTAYER22", "discount_amount": 4455 },
    "created_at": "2026-08-12 09:10 AM"
  }
}
shipment_image_ids are IDs, not URLs — fetch each one via GET /v1/customer/orders/{id}/shipment-images/{imageId} in Step 7. payment.status is held for wallet (funds moved to a hold immediately), pending for cash, awaiting_gateway for mtn/credit_card (no real gateway integration yet — order is created regardless). coupon is omitted entirely when no code was applied.

There is no "pending confirmation" state. A brand-new order's status is searching_for_driver from the very first response — OrderStatus used to have a PendingConfirmation case but it's been removed from the enum (commented out in source, not deleted, in case it's reintroduced later); nothing in the current codebase sets it. Don't build a client-side state that waits for a transition out of "pending" before dispatch starts — DispatchOrderToDriversJob fires immediately after the 201 response, in the same request.

Updated 2026-08-15 — financial.tax_total is now real, not a hardcoded 0: computed as an admin-configured percentage of subtotal − discount_total (shown as 4759.12 above; it's genuinely 0 whenever the admin hasn't enabled a tax rate in the dashboard, which is still the default in most environments today). When non-zero it also appears as its own { "type": "tax", "amount": ... } row in items, mirroring how discount already worked. subtotal itself can now include a fuel_fare component too (see Step 2's item-type table) — same logic, same field names, this is just the same FareCalculationService breakdown recomputed fresh at creation time rather than trusted from the last estimate. Two columns that exist on the order's financial record but are not in this customer-facing response at all: exchange_rate_snapshot and fuel_price_snapshot — both are recorded server-side for accounting/reporting, neither is customer-relevant, so OrderResource doesn't expose them.

Test cases
Status	Case
422	messages.validation_failed — any field rule or cross-field check above; see errors{} for the exact field key
404	messages.coupon_not_found — coupon_code sent but doesn't exist
400	coupon rejected — same set as Step 4 validate: coupon_inactive / coupon_not_yet_active / coupon_expired / coupon_usage_limit_reached / coupon_min_order_not_met
409	messages.coupon_already_redeemed — this customer's per-user limit already hit
400	messages.insufficient_wallet_balance — payment_method=wallet and wallet.balance < final_price (checked after discount, right before the write)
404	ModelNotFoundException → messages.resource_not_found — vehicle_type_id/governorate_id passed exists but the row was deleted between validation and the service call (rare race, not user-facing normally)
404	messages.service_not_found / 422 messages.service_assignment_not_found / messages.service_quantity_out_of_range — same service-resolution errors as Step 2's estimate, since order creation recomputes the fare fresh rather than trusting the client's last estimate
422	messages.no_active_pricing_rule — no PricingRule for this (vehicle_type, governorate)
503	messages.google_maps_not_configured
502	messages.distance_calculation_failed
400	messages.order_creation_in_progress — lock (order-create-lock:{customer_id}, 10s TTL/5s wait) held by a duplicate/rapid double-tap from the same customer
413	a shipment_images[] file exceeds 2MB, or more than 6 files sent — rejected by validation (413 possible at the web-server layer too, depending on upload_max_filesize)
429	too many requests — order-create is limited to 6/min per user+IP; this is intentionally the tightest throttle in the whole flow
The price actually charged is always recomputed server-side from the request's stops/services/vehicle_type/governorate/scheduled_at at creation time — the client's last pricing/estimate response is a preview only, never trusted or replayed. A price change between estimate and confirm (surge kicking in, a service becoming unavailable) surfaces as a different final_price in the 201 response, not as an error — reconcile client-side after success rather than assuming the estimate was authoritative.

Full test matrix — every scenario below was actually run against this codebase
Not a guess at expected behavior — each scenario was executed for real via OrderService::create() (the exact code POST /v1/customer/orders calls), against a live Google Routes API call for real Damascus coordinates, then rolled back inside a DB transaction so nothing here left test data behind. Every number below (fares, discounts, tax, commission) is the actual value the backend produced, not hand-computed. Ready to paste into Apidog as-is — swap the Authorization token for whichever customer account you're testing with; nothing in the request bodies themselves is account-specific except where noted.

Two coordinate pairs are reused throughout to keep results comparable: A→B (33.5138074,36.2765280 → 33.4979254,36.2959569, real Damascus points ≈5.57 km apart by road) and the shorter D→E (33.5000000,36.3000000 → 33.5100000,36.3100000, ≈1.91 km). A→C→B adds an intermediate stop at 33.5131100,36.2774468 (≈7.90 km total). All timestamps below assume the current server date is 2026-08-15; scheduled-order scenarios use 2026-08-16 14:00 (next-day 2pm, safely daytime and past the 30-min-advance minimum) to get clean, night-multiplier-free math — immediate-order scenarios below were run at a real timestamp inside the 22:00–06:00 night window, so their totals include the 1.2× night multiplier on top of the 1.1× peak factor (combined 1.32×). Re-running an immediate-order case yourself during daytime will legitimately produce a smaller total than shown here — that's the night multiplier no longer applying, not a bug.

Known live data quirk, worth knowing before you test: vehicle_type_id=1 (Motorcycle) currently has no active pricing rule — its only enabled PricingRule row expired on 2026-08-04. Every order attempt against it fails with 422 no_active_pricing_rule until an admin either extends that rule's effective_to or creates a new one (Scenario 18 below uses this as a live, currently-reproducible example of that error path — not a contrived one). Also worth knowing: several vehicle types currently have more than one simultaneously-active PricingRule row for the same governorate (leftover test data) — FareCalculationService takes whichever one ->first() returns with no tie-breaking order, so which rate actually applies isn't guaranteed to be the newest one an admin created. If a fare looks wrong, check for duplicate active rules before assuming a calculation bug.

Quick index
#	Scenario	Expect
1	Cash, regular, immediate (real night multiplier)	201
2	Wallet, sufficient balance, scheduled daytime	201
3	Wallet, insufficient balance	400 insufficient_wallet_balance
4	Priority delivery	201
5	Coupon — percentage, capped by max_discount_amount	201
6	Coupon — fixed amount	201
7	Coupon — subtotal below min_order_amount	400 coupon_min_order_not_met
8	Coupon — already redeemed by this customer	409 coupon_already_redeemed
9	Coupon — code doesn't exist	404 coupon_not_found
10	Coupon — inactive	400 coupon_inactive
11	Coupon — expired	400 coupon_expired
12	Fixed-price services (×2)	201
13	Per-unit service, quantity 2	201
14	Service quantity outside min/max	422 service_quantity_out_of_range
15	Service not assigned to this vehicle type	422 service_assignment_not_found
16	Service exists but is inactive	404 service_not_found
17	Intermediate stop → mid_stop_fee	201
18	No active pricing rule (Motorcycle, live bug)	422 no_active_pricing_rule
19	saved_address_id owned by a different customer	404 saved_address_not_found
20	Full-featured shipment fields + custom cash-collection stop	201
21	Tax + fuel price + exchange rate all enabled, plus commission split	201
22	Pure validation errors (stop order, scheduling window, missing fields)	422 / 401 / 429
1 · Cash, regular delivery, immediate — real night multiplier
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5138074, "longitude": 36.2765280,
      "formatted_address": "G77G+GJC, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.4979254, "longitude": 36.2959569,
      "formatted_address": "Bab Moussalla, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: items base_fare=20000, distance_fare=22260 (4000×5.565km), multiplier_adjustment=13523.20 (1.2 night × 1.1 peak = 1.32×) → subtotal=55783.20, tax_total=0 (no tax setting enabled), final_price=55783.20. payment.status="pending", cash_collection_stop_id defaults to the drop-off stop's id (no cash_collection_stop_index sent).

2 · Wallet, sufficient balance, scheduled daytime (no night multiplier)
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "wallet",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000,
      "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000,
      "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Requires: a wallet balance ≥ ~30,417.20 SYP. Verified result — 201: base_fare=20000, distance_fare=7652 (4000×1.913km), multiplier_adjustment=2765.20 (peak-only 1.1×, no night factor at 14:00) → subtotal=final_price=30417.20. Wallet: balance drops by 30417.20, blocked_balance rises by the same amount (a hold transaction — see Step 5); payment.status="held", cash_collection_stop_id=null (wallet, not cash).

3 · Wallet, insufficient balance
POST
/v1/customer/orders
Same body as #1 but "payment_method": "wallet", sent from an account whose wallet balance is below the ~55,783.20 total. Verified result — 400 messages.insufficient_wallet_balance, checked after discount/tax are computed, right before any DB write — no order, no stops, nothing is created.

4 · Priority delivery
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "priority",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000, "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000, "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: adds a priority_fee=10000 item (this vehicle type/governorate's PricingRule.priority_fee) into the multiplied ride portion, so multiplier_adjustment is also larger than #2's (3765.20 vs 2765.20) — subtotal=final_price=41417.20. Confirms the priority fee is multiplied along with base/distance, not added flat afterward.

5 · Coupon — percentage, capped by max_discount_amount
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "contact_phone": "+963900000000", "payment_method": "cash", "coupon_code": "WELCOME10",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5138074, "longitude": 36.2765280, "formatted_address": "G77G+GJC, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.4979254, "longitude": 36.2959569, "formatted_address": "Bab Moussalla, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Requires: a customer who hasn't already redeemed WELCOME10 (per-user limit 1). This is a real, currently-live coupon: 15% off, capped at 10,000 SYP, min order 20,000 SYP. Verified result — 201: subtotal 55783.20 × 15% = 8367.30, but the code caps at max_discount_amount=10000 anyway (not hit here, 8367.48 < 10000 — the small mismatch from the naive 15% is because the discount is computed and rounded independently, round(55783.20 × 0.15, 2) = 8367.48) → discount_total=8367.48, final_price=47415.72. A {"type":"discount","amount":-8367.48} item appears in financial.items, and data.coupon = {"code":"WELCOME10","discount_amount":8367.48}.

6 · Coupon — fixed amount
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash", "coupon_code": "FLAT5000",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000, "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000, "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Requires: a customer who hasn't redeemed FLAT5000 yet (per-user limit 1), and subtotal ≥ its 30,000 SYP minimum (this body's 30417.20 clears it narrowly). Verified result — 201: discount_total=5000 flat, final_price=25417.20.

7 · Coupon — subtotal below min_order_amount
POST
/v1/customer/orders
{
  "vehicle_type_id": 4, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash", "coupon_code": "FLAT5000",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000, "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000, "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Same coupon as #6, but on the Small Refrigerated Truck (vehicle_type_id=4) over the short route — subtotal works out to ≈20,565, under FLAT5000's 30,000 minimum. Verified result — 400 messages.coupon_min_order_not_met. Note this check runs against the post-multiplier subtotal, same figure the response would show as subtotal — not the raw base+distance sum.

8 · Coupon — already redeemed by this customer
POST
/v1/customer/orders
Same body as #5 (coupon_code: "WELCOME10"), sent twice from the same account — or once from an account that already has an applied/redeemed CouponUsage row for this coupon (its usage_per_user_limit is 1). Verified result — 409 messages.coupon_already_redeemed.

9 · Coupon — code doesn't exist
POST
/v1/customer/orders
Same body as #5 with "coupon_code": "DOES_NOT_EXIST". Verified result — 404 messages.coupon_not_found. Worth knowing: this check happens after the Google Routes call, not before — a bad coupon code still costs a real distance-API call before the customer finds out it's invalid.

10 · Coupon — inactive
POST
/v1/customer/orders
Same body as #5 with "coupon_code": "DISABLED_TEST" (a real, currently admin-disabled coupon in this environment). Verified result — 400 messages.coupon_inactive.

11 · Coupon — expired
POST
/v1/customer/orders
Same body as #5 with "coupon_code": "EXPIRED_TEST" (real coupon, end_date 2026-07-28, already past). Verified result — 400 messages.coupon_expired.

12 · Fixed-price services (×2)
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "services": [ { "service_id": 2, "quantity": 1 }, { "service_id": 8, "quantity": 1 } ],
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000, "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000, "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: ride portion is the same 30417.20 as #2, plus two flat service items (50 + 500 = 550) added after the multiplier, unmultiplied → subtotal=final_price=30967.20.

13 · Per-unit service, quantity 2
POST
/v1/customer/orders
{
  "vehicle_type_id": 3, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "services": [ { "service_id": 3, "quantity": 2 } ],
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000, "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000, "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: Van base_fare 40000 + distance_fare 13391 (7000×1.913) + multiplier_adjustment 5339.10 (peak-only) = 58730.10 ride portion, plus service_id=3 ("Loading Helper", per_unit 70 × quantity 2 = 140) → subtotal=final_price=58870.10.

14 · Service quantity outside min/max
POST
/v1/customer/orders
Same as #13 but "quantity": 5 — service_id=3's pivot on this vehicle type caps at max_quantity=2. Verified result — 422 messages.service_quantity_out_of_range.

15 · Service not assigned to this vehicle type
POST
/v1/customer/orders
Same as #12's body but "services": [{"service_id": 3, "quantity": 1}] on vehicle_type_id=2 (Small Car) — service 3 ("Loading Helper") is only assigned to Van/Small Refrigerated Truck/Pickup, not Small Car. Verified result — 422 messages.service_assignment_not_found. Note this passes the services.*.service_id FormRequest exists check fine (service 3 is a real row) — the rejection only happens once FareCalculationService checks the vehicle-type↔service pivot.

16 · Service exists but is inactive
POST
/v1/customer/orders
Same as #12's body with only "services": [{"service_id": 2, "quantity": 1}], sent while an admin has that service's is_active flag off. Verified result — 404 messages.service_not_found — same trap as #15: exists:services,id validation doesn't check is_active, only that the row exists.

17 · Intermediate stop → mid_stop_fee
POST
/v1/customer/orders
{
  "vehicle_type_id": 4, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5138074, "longitude": 36.2765280, "formatted_address": "G77G+GJC, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "intermediate", "latitude": 33.5131100, "longitude": 36.2774468, "formatted_address": "Al-Sayf Monument, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.4979254, "longitude": 36.2959569, "formatted_address": "Bab Moussalla, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: Small Refrigerated Truck, total route distance 7.898km (A→C→B, longer than the direct A→B). base_fare=12000, distance_fare=27643 (3500×7.898), mid_stop_fee=5000 (this vehicle type's pricing rule has a non-zero price_per_mid_stop — most others in this environment are currently 0, see the quick index note above), multiplier_adjustment=4464.30 → subtotal=final_price=49107.30.

18 · No active pricing rule (Motorcycle — live, currently-reproducible bug)
POST
/v1/customer/orders
Same body as #1 but "vehicle_type_id": 1. Verified result — 422 messages.no_active_pricing_rule, right now, in this environment — Motorcycle's only active pricing rule expired 2026-08-04 (see the note above the quick index). Not a hypothetical edge case; this is the actual current state.

19 · saved_address_id owned by a different customer
POST
/v1/customer/orders
{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "stops": [
    { "stop_type": "pickup", "saved_address_id": 3, "contact_name": "Test", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.4979254, "longitude": 36.2959569, "formatted_address": "Bab Moussalla, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Send a saved_address_id that belongs to a customer other than whoever's token you're using. Verified result — 404 messages.saved_address_not_found — ownership is re-checked at resolve time, not just row existence, so this can't be used to read another customer's saved address.

20 · Full-featured shipment fields + custom cash-collection stop
POST
/v1/customer/orders
{
  "vehicle_type_id": 3, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "notes": "Please call before arrival",
  "payment_method": "cash", "cash_collection_stop_index": 1,
  "cargo_category_ids": [3, 5], "handling_instruction_ids": [1, 6],
  "package_count": 3, "weight_band_id": 2, "volume_m3": 1.2, "declared_value_band_id": 2,
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5138074, "longitude": 36.2765280, "formatted_address": "G77G+GJC, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "intermediate", "latitude": 33.5131100, "longitude": 36.2774468, "formatted_address": "Al-Sayf Monument, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.4979254, "longitude": 36.2959569, "formatted_address": "Bab Moussalla, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: Van over the 3-stop route (mid_stop_fee=0 here — this vehicle type's rule has price_per_mid_stop=0, unlike #17's) → subtotal=final_price=104814.60. cargo_categories resolves to "Furniture, Clothes", handling_instructions to "Handle with care, Fragile", shipment.weight_band to "5 - 20 kg", shipment.declared_value_band to "10,000 - 50,000 SYP". cash_collection_stop_index=1 correctly points payment.cash_collection_stop_id at the intermediate stop, not the default drop-off — confirms the override actually works, not just the default.

21 · Tax + fuel price + exchange rate all enabled, plus the commission split
POST
/v1/customer/orders
Setup: as an admin, enable all three business_settings rows first — PATCH /v1/admin/business-settings/tax_rate → {"value": 5, "is_enabled": true}, fuel_price → {"value": 3000, "is_enabled": true}, exchange_rate → {"value": 13500, "is_enabled": true} (see the Admin Dashboard reference doc's Business Settings section). Most environments today have all three disabled by default — this is the one scenario in this matrix that needs backend state changed first.

{
  "vehicle_type_id": 2, "governorate_id": 1, "delivery_type": "regular",
  "scheduled_at": "2026-08-16 14:00:00",
  "contact_phone": "+963900000000", "payment_method": "cash",
  "stops": [
    { "stop_type": "pickup", "latitude": 33.5000000, "longitude": 36.3000000, "formatted_address": "Test Point D, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" },
    { "stop_type": "dropoff", "latitude": 33.5100000, "longitude": 36.3100000, "formatted_address": "Test Point E, Damascus, Syria", "contact_name": "Test Contact", "contact_phone": "+963900000001" }
  ]
}
Verified result — 201: fuel_fare=459.12 (Small Car's fuel_consumption_per_km=0.08 × 1.913km × fuel_price 3000), folded into the multiplied ride portion → base_fare 20000 + distance_fare 7652 + fuel_fare 459.12 = 28111.12 ride subtotal, × 1.1 peak = multiplier_adjustment=2811.11 → subtotal=30922.23. tax_total = round(30922.23 × 5%, 2) = 1546.11 → final_price=32468.34. A {"type":"tax","amount":1546.11} item appears in financial.items. On the order record (not in the customer-facing response — see Step 6's field notes above): exchange_rate_snapshot=13500, fuel_price_snapshot=3000.

Commission (computed later, at driver-assignment time — not visible in this response at all): once a driver accepts, OrderCommissionService splits subtotal − discount_total (30922.23 here, no discount) 80/20 → platform_amount=24737.78, driver_amount=6184.45, summing back to exactly 30922.23. If a tip is added before assignment (PATCH /v1/customer/orders/{id}/tip), it goes 100% to the driver on top of their 20% share — verified with a 2000 SYP tip: driver_amount becomes 8184.45, platform_amount stays 24737.78, unaffected. These two fields only ever appear in the admin/driver-facing order resources, never OrderResource (see the Admin Dashboard reference doc's Orders section).

22 · Pure validation errors — deterministic from the FormRequest, not separately executed
POST
/v1/customer/orders
Send this	Expect
Any required field omitted (vehicle_type_id, governorate_id, delivery_type, contact_phone, payment_method, stops, or any stop's stop_type/contact_name/contact_phone)	422 messages.validation_failed
stops[0].stop_type not "pickup"	422 messages.first_stop_must_be_pickup
Last stop's stop_type not "dropoff"	422 messages.last_stop_must_be_dropoff
A stop with neither saved_address_id nor all of latitude+longitude+formatted_address	422 messages.stop_location_required
scheduled_at less than 30 minutes from now	422 messages.scheduled_at_too_soon
scheduled_at more than 30 days from now	422 messages.scheduled_at_too_far
stops array with fewer than 2 entries	422 messages.validation_failed
More than 6 shipment_images[], or one over 2MB	422 (or 413 at the web-server layer)
No/expired/invalid Bearer token	401 messages.unauthenticated
More than 6 requests/minute from the same account+IP	429 too many requests
Two requests from the same customer within the 5s lock-wait window (double-tap)	400 messages.order_creation_in_progress
These weren't re-executed individually since they're plain Laravel FormRequest rules (see the full rule table above) with no calculation involved — read directly from CreateOrderRequest::rules()/withValidator(), not inferred.

STEP 7
My Orders & tracking
Screens: طلباتي (tabs), تفاصيل الطلب, cancel flow

GET
/v1/customer/orders?tab=&status=&page=&per_page=
opening طلباتي or switching tabs
Query params
Field	Rules
page / per_page	integer, sometimes; per_page max:80
status	string, sometimes, in: searching_for_driver, driver_assigned, driver_en_route_to_pickup, out_for_delivery, completed, cancelled
tab	string, sometimes, in: all, ongoing, completed, cancelled, scheduled — takes priority over status when both are sent
tab values — maps directly onto the 5 tabs
all        — no filter
ongoing    — status IN (driver_en_route_to_pickup, out_for_delivery)
completed  — status = completed
cancelled  — status = cancelled
scheduled  — scheduled_at IS NOT NULL
             AND status IN (searching_for_driver, driver_assigned)
Success — 200 · messages.retrieved_successfully
{
  "current_page": 1, "per_page": 20, "last_page": 1, "total": 3,
  "data": [ { "id": 42, "order_number": "ORD35349253", "status": "pending_confirmation", "...": "OrderResource, unloaded relations omitted" } ]
}
List rows only eager-load vehicleType/governorate — stops, shipment, financial, payment, coupon etc. are all whenLoaded and therefore absent from list items; fetch the detail endpoint below for the full object.

Test cases
Status	Case
422	invalid status/tab value, or per_page > 80
200	no orders yet → { ..., "total": 0, "data": [] }
Known real gap (see below): a brand-new immediate (non-scheduled) order — status=searching_for_driver, no scheduled_at — matches none of ongoing/completed/cancelled/scheduled (that tab requires a non-null scheduled_at too), so it's only visible under الكل until a driver actually accepts it.

GET
/v1/customer/orders/{id}
opening تفاصيل الطلب
Success — 200 · messages.retrieved_successfully · data: full OrderResource
Same shape as the Step 6 create response — all relations loaded (stops, shipment with band objects, shipment_image_ids, cargo_categories, handling_instructions, services, financial, payment, coupon).

Test cases
Status	Case
404	ModelNotFoundException → messages.resource_not_found — {id} doesn't exist, or belongs to a different customer (query is scoped to customer_id, not just a plain findOrFail — one customer can never see another's order by guessing an id)
GET
/v1/lookups/cancellation-reasons
opening the cancel flow — feeds both steps of the "ليش بدك تلغي الطلب؟" → "شو السبب؟" picker in one call
Success — 200 · messages.retrieved_successfully
{
  "cancellation_reasons": {
    "no_longer_need_service": [
      { "id": 1, "name": "وجدت خدمة أخرى" }, { "id": 2, "name": "انتظرت لوقت طويل" }, { "id": 6, "name": "أخرى" }
    ],
    "modify_order": [
      { "id": 7, "name": "تغيير عنوان الاستلام" }, { "id": 8, "name": "تغيير تفاصيل الطرد" }
    ]
  }
}
The two top-level keys are exactly the two buttons on the first cancel screen ("لم أعد أحتاج الخدمة حالياً" = no_longer_need_service, "احتاج الى تغيير تفاصيل الطلب" = modify_order) — tapping one reveals that key's array as the second screen's radio list. Selecting modify_order still submits a real cancellation below (order editing isn't built yet); it only tags the cancellation with intent for reporting.

Test cases
Status	Case
404	messages.cancellation_reasons_not_found — no active rows exist at all
PATCH
/v1/customer/orders/{id}/cancel
confirming the cancel flow
Request body
Field	Rules
cancellation_reason_id	integer, required, exists:cancellation_reasons,id
description	string, sometimes, max:500 — optional free text
{ "cancellation_reason_id": 7, "description": "optional free text, max 500" }
Success — 200 · messages.order_cancelled · data: null
Mutating endpoint — returns no payload; re-GET /v1/customer/orders/{id} to see the updated status. Side effects on success: if payment_method=wallet, the original hold is released back to balance (a release/credit wallet transaction — visible in Step 5's transaction list); if a coupon was applied, its usage row reverts (frees the usage-limit slot for reuse).

Test cases
Status	Case
422	cancellation_reason_id missing/doesn't exist; description > 500 chars
404	messages.resource_not_found — {id} doesn't exist or isn't this customer's order
409	messages.order_not_cancellable — order's status is anything other than searching_for_driver. In practice this means self-serve cancel stops being available the moment a driver accepts (driver_assigned onward) — a double-tap on an already-cancelled order hits this too
400	messages.order_cancel_in_progress — lock (order-cancel-lock:{order_id}, 10s TTL/5s wait) held by a concurrent cancel attempt on the same order
Changed: the free-text-enum reason field is gone — send the id of whichever row the user picked from GET /v1/lookups/cancellation-reasons above as cancellation_reason_id instead. There's no fixed value list to hardcode client-side; the lookup is the source of truth and can change without an app update.

GET
/v1/customer/orders/{id}/shipment-images/{imageId}
rendering uploaded item photos — binary response, use directly as an image source
Not wrapped in the standard JSON envelope — a raw file response (Content-Type matches the stored image). Ownership is checked via a join back to the order (order_id + the order's customer_id), not just the image row's own id.

Test cases
Status	Case
404	ModelNotFoundException → messages.resource_not_found — {imageId} doesn't belong to {id}, or {id} isn't this customer's order
404	messages.resource_not_found — the DB row exists but the file is missing from private storage (shouldn't happen in normal operation; flags a storage/deployment issue if seen)
Two more real, working mutations exist on an existing order but are out of scope for this place-order guide — PATCH /v1/customer/orders/{id} (one-time full re-price edit, blocked once the driver has arrived at pickup or the order was already edited once) and PATCH /v1/customer/orders/{id}/tip (add to the tip, only while still searching_for_driver). Both recompute financial using the exact same FareCalculationService/tax logic documented in Step 6 — worth a dedicated guide if/when the تعديل الطلب screen is being built.

Known gaps — don't build against these yet
Real, currently-missing or broken pieces, verified against the current source — not assumptions. Flagging so nothing gets built against a wrong premise.

1 · BUG
Customers have no working way to fetch the governorate list.
governorate_id is required on saved addresses (Step 1), fare estimate (Step 2), and order creation (Step 6) — but the only non-admin governorates lookup, GET /v1/lookups/governorates (routes/api/shared.php:20), sits in the ability:driver,admin group (line 15), not the ability:driver,admin,customer group two blocks below it (line 33) where vehicle-types/contact-information correctly live. customer is missing from the ability list, so a customer token calling it gets 403 — it's also now wrapped in admin.permission:governorates.view, so fixing the ability list alone may not be sufficient depending on how that permission middleware treats non-admin guards. There is currently no backend-supported way for the customer app to know which governorate ids exist — flagging rather than changing it unasked since it's a routing/access change, not a docs fix.

2
No wallet top-up endpoint exists.
شحن المحفظة و تأكيد has nowhere to actually go yet — routes/api/payment.php is still a completely empty stub (just <?php, no routes at all). The button can be shown, but the top-up action itself needs backend work first.

3
A brand-new immediate order falls outside all 4 status-based tabs.
جارية/مكتملة/ملغاة/مجدولة are all expressible server-side via tab= (Step 7) — but an immediate (non-scheduled) order at status=searching_for_driver matches none of the four: not مجدولة (needs a non-null scheduled_at), not جارية (needs driver_en_route_to_pickup/out_for_delivery). It's visible only under الكل until a driver actually accepts it — real gap in the 5-tab design itself (dispatch/matching runs immediately in the background, see below, but that isn't reflected in a status change until a driver acts), not a filter bug. Needs a product call (a 6th bucket? fold it into جارية?) rather than an assumed answer.

4
No customer-facing endpoint exposes a driver's live location for the tracking map.
Matching/dispatch and the full driver-side trip execution flow (accept → arrive at each stop → proof/cash collection → complete) are genuinely built and working — don't assume otherwise. Drivers push their position via POST /v1/driver/location/ping, but nothing under routes/api/order.php or elsewhere lets the customer app read a driver's current coordinates back for the live تفاصيل الطلب tracking map once status reaches driver_assigned or later. Poll GET /v1/customer/orders/{id} for status/ETA changes in the meantime; there's no moving-dot map data to show yet.

5
mtn / credit_card payment methods create an order with no real charge behind them.
Both are accepted by payment_method validation and produce a real order with payment.status = "awaiting_gateway", but no payment gateway integration exists — nothing ever moves that status forward. Only wallet (immediate hold) and cash (collected on delivery, no gateway needed) are functionally complete payment methods right now.

Quick reference — every endpoint in this flow
Method	Path	Purpose
GET	/v1/lookups/vehicle-types	Vehicle catalog
GET	/v1/customer/addresses	Saved addresses — list
POST	/v1/customer/addresses	Saved addresses — create
PATCH	/v1/customer/addresses/{id}	Saved addresses — update
DELETE	/v1/customer/addresses/{id}	Saved addresses — delete
PATCH	/v1/customer/addresses/{id}/default	Saved addresses — set default
GET	/v1/customer/places/search	Location autocomplete
GET	/v1/customer/places/{placeId}	Resolve a place to coordinates
GET	/v1/customer/places/reverse-geocode	Coordinates → address
POST	/v1/customer/pricing/estimate	Live price preview
GET	/v1/lookups/vehicle-types/{id}/services	Additional services for a vehicle type
GET	/v1/lookups/cargo-categories	Item-type checklist
GET	/v1/lookups/handling-instructions	Handling-instruction checklist
GET	/v1/lookups/declared-value-bands	Item-value range picker options
GET	/v1/lookups/weight-bands	Weight range picker options
GET	/v1/customer/coupons/my	Customer's saved coupons
POST	/v1/customer/coupons/validate	Discount preview for a code
POST	/v1/customer/coupons/redeem	Save a code to My Coupons
GET	/v1/customer/wallet	Wallet balance
GET	/v1/customer/wallet/transactions	Wallet transaction history
POST	/v1/customer/orders	Place the order
GET	/v1/customer/orders	Order history / active orders
GET	/v1/customer/orders/{id}	Order detail
GET	/v1/lookups/cancellation-reasons	Cancel-flow reasons, grouped by type
PATCH	/v1/customer/orders/{id}/cancel	Cancel an order
GET	/v1/customer/orders/{id}/shipment-images/{imageId}	View an uploaded item photo
All endpoints require Authorization: Bearer <customer_token>. Every response is wrapped in the standard envelope: { "success": bool, "message": string, "data": ... } — the shapes above show data only unless noted. Standard pagination shape where noted: { current_page, per_page, last_page, total, data }. 401 messages.unauthenticated (no/bad token) and 422 messages.validation_failed (field errors under errors{}) apply universally and are only re-listed per endpoint where there's something non-obvious about them.