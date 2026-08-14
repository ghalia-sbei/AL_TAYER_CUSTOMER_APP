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
Request body
Field	Rules
vehicle_type_id	integer, required, exists:vehicle_types,id
governorate_id	integer, required, exists:governorates,id
is_priority	boolean, sometimes (default false)
scheduled_at	date, sometimes — affects the night-rate multiplier if present, no min/max window check here (unlike Step 6)
stops	array, required, min:2
stops.*.stop_type	string, required, in: pickup, intermediate, dropoff
stops.*.saved_address_id	integer, sometimes, exists:saved_addresses,id — OR latitude+longitude below
stops.*.latitude / longitude	numeric, sometimes, between:-90..90 / -180..180
services	array, sometimes
services.*.service_id	integer, required, exists:services,id
services.*.quantity	integer, required, min:1
No contact_phone, contact_name, cargo_category_ids, or band fields here — this endpoint only prices the route + services, it doesn't validate the full order shape. First/last stop_type ordering is not cross-field-checked here either (unlike Step 6) — send stops in pickup→dropoff order but a malformed order won't 422.

{
  "vehicle_type_id": 3, "governorate_id": 1, "is_priority": true,
  "stops": [
    { "stop_type": "pickup", "saved_address_id": 3 },
    { "stop_type": "intermediate", "latitude": 33.5276, "longitude": 36.2937 },
    { "stop_type": "dropoff", "saved_address_id": 5 }
  ],
  "services": [ { "service_id": 2, "quantity": 1 } ]
}
Success — 200 · messages.retrieved_successfully
{
  "pricing_rule_id": 3, "currency": "SYP", "distance_km": 5.06,
  "multipliers": { "night": 1.2, "surge": 1.0, "peak": 1.1, "weather": 1.0, "holiday": 1.0, "combined": 1.32 },
  "items": [
    { "type": "base_fare", "amount": 40000 },
    { "type": "distance_fare", "amount": 35392 },
    { "type": "mid_stop_fee", "amount": 0 },
    { "type": "priority_fee", "amount": 0 },
    { "type": "multiplier_adjustment", "amount": 24125.44 },
    { "type": "service", "service_id": 2, "name": "التوصيل من الباب للباب", "quantity": 1, "unit_price": 50, "amount": 50 }
  ],
  "subtotal": 99637.44,
  "distance_meters": 5056, "duration_minutes": 12
}
mid_stop_fee/priority_fee items are only present when they're actually non-zero (intermediate stops exist / is_priority=true); multiplier_adjustment only appears when the combined multiplier isn't exactly 1.0. Don't assume a fixed items length client-side.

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
Re-fire this on any input that affects price: a stop added/removed, a service toggled, priority switched, scheduled_at changed. It has no side effects — safe to call on every relevant state change, no debounce required beyond normal typing debounce for stop search.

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
subtotal	numeric, required, min:0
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
There's no dedicated "can I afford this" endpoint — compare balance against the order total (subtotal minus any discount) client-side to decide which button to render: enough balance → plain تأكيد الطلب; not enough → شحن المحفظة و تأكيد (see Known Gaps — the top-up action itself has nowhere to go yet).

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
    "status": "pending_confirmation", "status_label": "بانتظار التأكيد",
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
      "subtotal": 99637.44, "discount_total": 4455, "tax_total": 0, "final_price": 95182.44,
      "currency": "SYP", "items": [ { "type": "base_fare", "amount": 40000 }, "..." ]
    },
    "payment": { "method": "wallet", "method_label": "المحفظة", "status": "held", "status_label": "محجوز",
      "amount": 95182.44, "currency": "SYP", "cash_collection_stop_id": null },
    "coupon": { "code": "ALTAYER22", "discount_amount": 4455 },
    "created_at": "2026-08-12 09:10 AM"
  }
}
shipment_image_ids are IDs, not URLs — fetch each one via GET /v1/customer/orders/{id}/shipment-images/{imageId} in Step 7. payment.status is held for wallet (funds moved to a hold immediately), pending for cash, awaiting_gateway for mtn/credit_card (no real gateway integration yet — order is created regardless). coupon is omitted entirely when no code was applied.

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

STEP 7
My Orders & tracking
Screens: طلباتي (tabs), تفاصيل الطلب, cancel flow

GET
/v1/customer/orders?tab=&status=&page=&per_page=
opening طلباتي or switching tabs
Query params
Field	Rules
page / per_page	integer, sometimes; per_page max:80
status	string, sometimes, in: pending_confirmation, searching_for_driver, driver_assigned, driver_en_route_to_pickup, out_for_delivery, completed, cancelled
tab	string, sometimes, in: all, ongoing, completed, cancelled, scheduled — takes priority over status when both are sent
tab values — maps directly onto the 5 tabs
all        — no filter
ongoing    — status IN (driver_en_route_to_pickup, out_for_delivery)
completed  — status = completed
cancelled  — status = cancelled
scheduled  — scheduled_at IS NOT NULL
             AND status IN (pending_confirmation, searching_for_driver, driver_assigned)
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
Known real gap (see below): an immediate (non-scheduled) order still sitting in pending_confirmation doesn't match any of the 4 status-based tabs — only الكل.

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
409	messages.order_not_cancellable — order's status is anything other than pending_confirmation. Today this is every non-cancelled order that isn't brand new — since no code transitions an order out of pending_confirmation yet except this very endpoint, in practice cancel only ever fails this way on a double-tap (already cancelled) or a stale cached screen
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
Known gaps — don't build against these yet
Real, currently-missing or broken pieces, verified against the current source — not assumptions. Flagging so nothing gets built against a wrong premise.

1 · BUG
Customers have no working way to fetch the governorate list.
governorate_id is required on saved addresses (Step 1), fare estimate (Step 2), and order creation (Step 6) — but the only non-admin governorates lookup, GET /v1/lookups/governorates, is gated to ability:driver,admin in routes/api/shared.php. customer is missing from that ability list (unlike the vehicle-types/contact-information lookups two lines below it in the same file, which correctly include all three). A customer token calling it today gets 403. There is currently no backend-supported way for the customer app to know which governorate ids exist — this likely blocks the flow entirely unless the client is hardcoding ids. One-line fix (ability:driver,admin,customer) if you want it — flagging rather than changing it unasked since it's a routing/access change, not a docs fix.

2
No wallet top-up endpoint exists.
شحن المحفظة و تأكيد has nowhere to actually go yet — routes/api/payment.php is still an empty stub. The button can be shown, but the top-up action itself needs backend work first.

3
Immediate pending_confirmation orders fall outside all 4 status-based tabs.
جارية/مكتملة/ملغاة/مجدولة are all expressible server-side via tab= (Step 7) — but an immediate (non-scheduled) order still sitting in pending_confirmation because matching hasn't started yet doesn't match any of the four filters, only الكل. Real gap in the 5-tab design itself, not a filter bug — needs a product call (a 6th bucket? fold it into جارية?) rather than an assumed answer.

4
Order editing isn't built.
The one-time "edit before a driver is assigned" flow (تعديل الطلب) is a real, deferred feature — not available yet. Cancel is the only mutation available on an existing order right now.

5
Matching/dispatch isn't built.
searching_for_driver, driver_assigned, driver_en_route_to_pickup, out_for_delivery, and completed exist in the status enum for forward-compatibility, but nothing in the backend transitions an order into them yet — every order sits at pending_confirmation until cancelled. As a direct consequence, order_not_cancellable (409) is unreachable today except via a double-cancel or stale screen — live tracking, the driver card, and the countdown timer for scheduled orders all depend on this phase.

6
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