;; title: carbon-calculator
;; version: 1.0.0
;; summary: A smart contract for calculating carbon footprints and recommending offset amounts
;; description: This contract allows users to calculate their carbon emissions based on various activities
;;              and provides recommendations for carbon offset amounts.

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-activity (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-not-found (err u103))

;; Activity type constants (kg CO2e per unit)
(define-constant emission-factor-car u220) ;; kg CO2e per 1000km
(define-constant emission-factor-flight u250) ;; kg CO2e per 1000km
(define-constant emission-factor-train u40) ;; kg CO2e per 1000km
(define-constant emission-factor-electricity u500) ;; kg CO2e per 1000kWh
(define-constant emission-factor-natural-gas u200) ;; kg CO2e per 1000kWh

;; Offset cost constant (micro-STX per kg CO2e)
(define-constant offset-cost-per-kg u100000) ;; 0.1 STX per kg CO2e

;; data vars
(define-data-var total-emissions-tracked uint u0)
(define-data-var total-users uint u0)

;; data maps
;; Store user's total carbon footprint
(define-map user-footprints
  principal
  {
    total-emissions: uint,
    last-updated: uint,
    activity-count: uint
  }
)

;; Store individual activity records
(define-map activity-records
  { user: principal, activity-id: uint }
  {
    activity-type: (string-ascii 20),
    amount: uint,
    emissions: uint,
    timestamp: uint
  }
)

;; Track activity count per user
(define-map user-activity-count principal uint)

;; Custom emission factors (can be updated by contract owner)
(define-map custom-emission-factors
  (string-ascii 20)
  uint
)

;; public functions

;; Calculate carbon footprint for a specific activity
(define-public (calculate-footprint (activity-type (string-ascii 20)) (amount uint))
  (let
    (
      (emission-factor (get-emission-factor activity-type))
      (emissions (/ (* amount emission-factor) u1000))
      (user-data (default-to
        { total-emissions: u0, last-updated: u0, activity-count: u0 }
        (map-get? user-footprints tx-sender)))
      (activity-id (default-to u0 (map-get? user-activity-count tx-sender)))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> emission-factor u0) err-invalid-activity)

    ;; Store activity record
    (map-set activity-records
      { user: tx-sender, activity-id: activity-id }
      {
        activity-type: activity-type,
        amount: amount,
        emissions: emissions,
        timestamp: stacks-block-height
      }
    )

    ;; Update user footprint
    (map-set user-footprints
      tx-sender
      {
        total-emissions: (+ (get total-emissions user-data) emissions),
        last-updated: stacks-block-height,
        activity-count: (+ (get activity-count user-data) u1)
      }
    )

    ;; Update activity count
    (map-set user-activity-count tx-sender (+ activity-id u1))

    ;; Update global stats
    (var-set total-emissions-tracked (+ (var-get total-emissions-tracked) emissions))
    (if (is-eq (get activity-count user-data) u0)
      (var-set total-users (+ (var-get total-users) u1))
      true
    )

    (ok { emissions: emissions, activity-id: activity-id })
  )
)

;; Get recommended offset amount in micro-STX
(define-public (get-offset-recommendation (emissions-kg uint))
  (ok (* emissions-kg offset-cost-per-kg))
)

;; Set custom emission factor (owner only)
(define-public (set-emission-factor (activity-type (string-ascii 20)) (factor uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set custom-emission-factors activity-type factor))
  )
)

;; Reset user's footprint (allows user to start fresh)
(define-public (reset-footprint)
  (let
    (
      (user-data (map-get? user-footprints tx-sender))
    )
    (asserts! (is-some user-data) err-not-found)
    (ok (map-delete user-footprints tx-sender))
  )
)

;; read only functions

;; Get emission factor for an activity type
(define-read-only (get-emission-factor (activity-type (string-ascii 20)))
  (match (map-get? custom-emission-factors activity-type)
    custom-factor custom-factor
    (if (is-eq activity-type "car")
      emission-factor-car
      (if (is-eq activity-type "flight")
        emission-factor-flight
        (if (is-eq activity-type "train")
          emission-factor-train
          (if (is-eq activity-type "electricity")
            emission-factor-electricity
            (if (is-eq activity-type "natural-gas")
              emission-factor-natural-gas
              u0
            )
          )
        )
      )
    )
  )
)

;; Get user's total footprint
(define-read-only (get-user-footprint (user principal))
  (ok (map-get? user-footprints user))
)

;; Get specific activity record
(define-read-only (get-activity-record (user principal) (activity-id uint))
  (ok (map-get? activity-records { user: user, activity-id: activity-id }))
)

;; Get user's activity count
(define-read-only (get-user-activity-count (user principal))
  (ok (default-to u0 (map-get? user-activity-count user)))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-emissions: (var-get total-emissions-tracked),
    total-users: (var-get total-users)
  })
)

;; Calculate total offset cost for user's footprint in micro-STX
(define-read-only (calculate-user-offset-cost (user principal))
  (match (map-get? user-footprints user)
    user-data (ok (* (get total-emissions user-data) offset-cost-per-kg))
    err-not-found
  )
)

;; Get offset cost per kg constant
(define-read-only (get-offset-cost-per-kg)
  (ok offset-cost-per-kg)
)
