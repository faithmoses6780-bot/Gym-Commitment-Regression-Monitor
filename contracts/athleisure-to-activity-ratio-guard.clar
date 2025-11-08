;; title: athleisure-to-activity-ratio-guard
;; version: 1.0.0
;; summary: Tracks the ratio between athleisure wear purchases and actual athletic activities
;; description: Ensures leggings are used for more than lounging and existential dread
;;              by monitoring purchase patterns against actual workout sessions

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-amount (err u101))
(define-constant err-invalid-duration (err u102))
(define-constant err-not-found (err u103))
(define-constant err-invalid-ratio (err u104))
(define-constant err-unauthorized (err u105))

;; Minimum acceptable ratio (activities per purchase)
(define-constant min-acceptable-ratio u3)

;; data vars
(define-data-var total-purchases uint u0)
(define-data-var total-activities uint u0)
(define-data-var global-ratio uint u0)

;; data maps

;; User purchase records
(define-map user-purchases
  principal
  {
    total-items: uint,
    total-spent: uint,
    last-purchase-block: uint
  }
)

;; User activity records
(define-map user-activities
  principal
  {
    total-sessions: uint,
    total-minutes: uint,
    last-activity-block: uint
  }
)

;; Individual purchase tracking
(define-map purchase-log
  { user: principal, purchase-id: uint }
  {
    item-name: (string-ascii 50),
    cost: uint,
    block-height: uint,
    timestamp: uint
  }
)

;; Individual activity tracking
(define-map activity-log
  { user: principal, activity-id: uint }
  {
    activity-type: (string-ascii 50),
    duration-minutes: uint,
    block-height: uint,
    timestamp: uint
  }
)

;; User commitment score
(define-map user-commitment-score
  principal
  {
    ratio: uint,
    score: uint,
    status: (string-ascii 20)
  }
)

;; Purchase counter per user
(define-map user-purchase-counter principal uint)

;; Activity counter per user
(define-map user-activity-counter principal uint)

;; public functions

;; Log a new athleisure purchase
(define-public (log-purchase (item-name (string-ascii 50)) (cost uint))
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
      (purchase-id (default-to u0 (map-get? user-purchase-counter user)))
      (current-purchases (default-to { total-items: u0, total-spent: u0, last-purchase-block: u0 }
                          (map-get? user-purchases user)))
    )
    ;; Validate inputs
    (asserts! (> cost u0) err-invalid-amount)
    (asserts! (> (len item-name) u0) err-invalid-amount)
    
    ;; Store purchase details
    (map-set purchase-log
      { user: user, purchase-id: purchase-id }
      {
        item-name: item-name,
        cost: cost,
        block-height: current-block,
        timestamp: current-block
      }
    )
    
    ;; Update user purchase totals
    (map-set user-purchases
      user
      {
        total-items: (+ (get total-items current-purchases) u1),
        total-spent: (+ (get total-spent current-purchases) cost),
        last-purchase-block: current-block
      }
    )
    
    ;; Increment purchase counter
    (map-set user-purchase-counter user (+ purchase-id u1))
    
    ;; Update global stats
    (var-set total-purchases (+ (var-get total-purchases) u1))
    
    ;; Recalculate commitment score
    (unwrap-panic (update-commitment-score user))
    
    (ok purchase-id)
  )
)

;; Log a workout activity
(define-public (log-activity (activity-type (string-ascii 50)) (duration-minutes uint))
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
      (activity-id (default-to u0 (map-get? user-activity-counter user)))
      (current-activities (default-to { total-sessions: u0, total-minutes: u0, last-activity-block: u0 }
                           (map-get? user-activities user)))
    )
    ;; Validate inputs
    (asserts! (> duration-minutes u0) err-invalid-duration)
    (asserts! (> (len activity-type) u0) err-invalid-duration)
    
    ;; Store activity details
    (map-set activity-log
      { user: user, activity-id: activity-id }
      {
        activity-type: activity-type,
        duration-minutes: duration-minutes,
        block-height: current-block,
        timestamp: current-block
      }
    )
    
    ;; Update user activity totals
    (map-set user-activities
      user
      {
        total-sessions: (+ (get total-sessions current-activities) u1),
        total-minutes: (+ (get total-minutes current-activities) duration-minutes),
        last-activity-block: current-block
      }
    )
    
    ;; Increment activity counter
    (map-set user-activity-counter user (+ activity-id u1))
    
    ;; Update global stats
    (var-set total-activities (+ (var-get total-activities) u1))
    
    ;; Recalculate commitment score
    (unwrap-panic (update-commitment-score user))
    
    (ok activity-id)
  )
)

;; Update user's commitment score based on activity/purchase ratio
(define-public (update-commitment-score (user principal))
  (let
    (
      (purchases (default-to { total-items: u0, total-spent: u0, last-purchase-block: u0 }
                  (map-get? user-purchases user)))
      (activities (default-to { total-sessions: u0, total-minutes: u0, last-activity-block: u0 }
                   (map-get? user-activities user)))
      (total-items (get total-items purchases))
      (total-sessions (get total-sessions activities))
      (ratio (if (> total-items u0)
               (/ (* total-sessions u100) total-items)
               u0))
      (score (calculate-score ratio))
      (status (get-status-string ratio))
    )
    ;; Update commitment score
    (map-set user-commitment-score
      user
      {
        ratio: ratio,
        score: score,
        status: status
      }
    )
    
    (ok { ratio: ratio, score: score, status: status })
  )
)

;; read only functions

;; Get user's purchase summary
(define-read-only (get-user-purchases (user principal))
  (ok (map-get? user-purchases user))
)

;; Get user's activity summary
(define-read-only (get-user-activities (user principal))
  (ok (map-get? user-activities user))
)

;; Get specific purchase details
(define-read-only (get-purchase-details (user principal) (purchase-id uint))
  (ok (map-get? purchase-log { user: user, purchase-id: purchase-id }))
)

;; Get specific activity details
(define-read-only (get-activity-details (user principal) (activity-id uint))
  (ok (map-get? activity-log { user: user, activity-id: activity-id }))
)

;; Get user's commitment score
(define-read-only (get-commitment-score (user principal))
  (ok (map-get? user-commitment-score user))
)

;; Get user's activity-to-purchase ratio
(define-read-only (get-activity-ratio (user principal))
  (let
    (
      (purchases (default-to { total-items: u0, total-spent: u0, last-purchase-block: u0 }
                  (map-get? user-purchases user)))
      (activities (default-to { total-sessions: u0, total-minutes: u0, last-activity-block: u0 }
                   (map-get? user-activities user)))
      (total-items (get total-items purchases))
      (total-sessions (get total-sessions activities))
    )
    (ok {
      purchases: total-items,
      activities: total-sessions,
      ratio: (if (> total-items u0)
               (/ (* total-sessions u100) total-items)
               u0)
    })
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-purchases: (var-get total-purchases),
    total-activities: (var-get total-activities),
    global-ratio: (if (> (var-get total-purchases) u0)
                    (/ (* (var-get total-activities) u100) (var-get total-purchases))
                    u0)
  })
)

;; Check if user meets minimum accountability threshold
(define-read-only (meets-threshold (user principal))
  (let
    (
      (score-data (map-get? user-commitment-score user))
    )
    (match score-data
      data (ok (>= (get ratio data) (* min-acceptable-ratio u100)))
      (ok false)
    )
  )
)

;; private functions

;; Calculate commitment score from ratio (0-100)
(define-private (calculate-score (ratio uint))
  (if (>= ratio u500)
    u100
    (if (>= ratio u400)
      u90
      (if (>= ratio u300)
        u75
        (if (>= ratio u200)
          u50
          (if (>= ratio u100)
            u25
            u10
          )
        )
      )
    )
  )
)

;; Get status string based on ratio
(define-private (get-status-string (ratio uint))
  (if (>= ratio u500)
    "Champion"
    (if (>= ratio u400)
      "Committed"
      (if (>= ratio u300)
        "Active"
        (if (>= ratio u200)
          "Trying"
          (if (>= ratio u100)
            "Struggling"
            "Fashion-Only"
          )
        )
      )
    )
  )
)

