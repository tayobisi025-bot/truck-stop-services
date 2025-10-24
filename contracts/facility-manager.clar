;; Truck Stop Services Contract
;; Fuel sales, parking management, driver amenities, and maintenance coordination

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-spot-occupied (err u102))
(define-constant err-invalid-checkout (err u103))

(define-data-var fuel-transaction-nonce uint u0)
(define-data-var parking-spot-nonce uint u0)
(define-data-var maintenance-request-nonce uint u0)

(define-map fuel-sales
  { transaction-id: uint }
  {
    driver: principal,
    fuel-type: (string-ascii 20),
    volume: uint,
    price-per-unit: uint,
    total-amount: uint,
    timestamp: uint
  }
)

(define-map parking-spots
  { spot-id: uint }
  {
    driver: (optional principal),
    occupied: bool,
    check-in-time: (optional uint),
    check-out-time: (optional uint),
    hourly-rate: uint
  }
)

(define-map driver-amenities
  { driver: principal }
  {
    shower-uses: uint,
    meal-purchases: uint,
    lounge-access: uint,
    last-updated: uint
  }
)

(define-map maintenance-requests
  { request-id: uint }
  {
    driver: principal,
    service-type: (string-ascii 50),
    description: (string-ascii 200),
    status: (string-ascii 20),
    submitted-at: uint,
    completed-at: (optional uint)
  }
)

(define-read-only (get-fuel-sale (transaction-id uint))
  (map-get? fuel-sales { transaction-id: transaction-id })
)

(define-read-only (get-parking-spot (spot-id uint))
  (map-get? parking-spots { spot-id: spot-id })
)

(define-read-only (get-amenity-usage (driver principal))
  (map-get? driver-amenities { driver: driver })
)

(define-read-only (get-maintenance-request (request-id uint))
  (map-get? maintenance-requests { request-id: request-id })
)

(define-public (record-fuel-sale (driver principal) (fuel-type (string-ascii 20)) (volume uint) (price-per-unit uint))
  (let
    (
      (new-id (+ (var-get fuel-transaction-nonce) u1))
      (total (* volume price-per-unit))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set fuel-sales
      { transaction-id: new-id }
      {
        driver: driver,
        fuel-type: fuel-type,
        volume: volume,
        price-per-unit: price-per-unit,
        total-amount: total,
        timestamp: stacks-block-height
      }
    )
    (var-set fuel-transaction-nonce new-id)
    (ok new-id)
  )
)

(define-public (initialize-parking-spot (spot-id uint) (hourly-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set parking-spots
      { spot-id: spot-id }
      {
        driver: none,
        occupied: false,
        check-in-time: none,
        check-out-time: none,
        hourly-rate: hourly-rate
      }
    )
    (ok true)
  )
)

(define-public (check-in-parking (spot-id uint) (driver principal))
  (let
    (
      (spot (unwrap! (map-get? parking-spots { spot-id: spot-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get occupied spot)) err-spot-occupied)
    (map-set parking-spots
      { spot-id: spot-id }
      (merge spot {
        driver: (some driver),
        occupied: true,
        check-in-time: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

(define-public (check-out-parking (spot-id uint))
  (let
    (
      (spot (unwrap! (map-get? parking-spots { spot-id: spot-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (get occupied spot) err-invalid-checkout)
    (map-set parking-spots
      { spot-id: spot-id }
      (merge spot {
        occupied: false,
        check-out-time: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

(define-public (record-amenity-use (driver principal) (amenity-type (string-ascii 20)))
  (let
    (
      (current (default-to 
        { shower-uses: u0, meal-purchases: u0, lounge-access: u0, last-updated: u0 }
        (map-get? driver-amenities { driver: driver })
      ))
    )
    (map-set driver-amenities
      { driver: driver }
      (merge current {
        shower-uses: (if (is-eq amenity-type "shower") (+ (get shower-uses current) u1) (get shower-uses current)),
        meal-purchases: (if (is-eq amenity-type "meal") (+ (get meal-purchases current) u1) (get meal-purchases current)),
        lounge-access: (if (is-eq amenity-type "lounge") (+ (get lounge-access current) u1) (get lounge-access current)),
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (submit-maintenance-request (driver principal) (service-type (string-ascii 50)) (description (string-ascii 200)))
  (let
    (
      (new-id (+ (var-get maintenance-request-nonce) u1))
    )
    (map-set maintenance-requests
      { request-id: new-id }
      {
        driver: driver,
        service-type: service-type,
        description: description,
        status: "pending",
        submitted-at: stacks-block-height,
        completed-at: none
      }
    )
    (var-set maintenance-request-nonce new-id)
    (ok new-id)
  )
)

(define-public (complete-maintenance (request-id uint))
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set maintenance-requests
      { request-id: request-id }
      (merge request {
        status: "completed",
        completed-at: (some stacks-block-height)
      })
    )
    (ok true)
  )
)

