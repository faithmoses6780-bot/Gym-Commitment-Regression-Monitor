;; title: membership-ROI-illusion-bursting-service
;; version: 1.0.0
;; summary: Calculates real cost per workout including motivational speeches to self
;; description: Provides brutal honesty about gym membership value by tracking actual usage
;;              and calculating the true ROI including all hidden costs

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-amount (err u201))
(define-constant err-no-membership (err u202))
(define-constant err-not-found (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-unauthorized (err u205))

;; Threshold for "good" utilization (visits per month)
(define-constant good-utilization-threshold u12)

;; data vars
(define-data-var total-memberships uint u0)
(define-data-var total-check-ins uint u0)
(define-data-var total-revenue uint u0)

;; data maps

;; User membership records
(define-map user-membership
  principal
  {
    monthly-cost: uint,
    total-paid: uint,
    start-block: uint,
    is-active: bool,
    membership-type: (string-ascii 30)
  }
)

;; User check-in records
(define-map user-check-ins
  principal
  {
    total-visits: uint,
    total-workout-minutes: uint,
    last-check-in-block: uint,
    current-month-visits: uint
  }
)

;; Individual check-in log
(define-map check-in-log
  { user: principal, check-in-id: uint }
  {
    workout-type: (string-ascii 50),
    duration-minutes: uint,
    block-height: uint,
    timestamp: uint
  }
)

;; Payment history
(define-map payment-history
  { user: principal, payment-id: uint }
  {
    amount: uint,
    payment-type: (string-ascii 30),
    block-height: uint,
    timestamp: uint
  }
)

;; Supplementary costs (parking, supplements, equipment, etc.)
(define-map supplementary-costs
  principal
  {
    parking-total: uint,
    supplements-total: uint,
    equipment-total: uint,
    other-total: uint
  }
)

;; ROI analysis
(define-map user-roi-stats
  principal
  {
    cost-per-visit: uint,
    utilization-rate: uint,
    reality-check-score: uint,
    status: (string-ascii 30)
  }
)

;; Counter for check-ins per user
(define-map user-check-in-counter principal uint)

;; Counter for payments per user
(define-map user-payment-counter principal uint)

;; public functions

;; Register or update membership
(define-public (register-membership (monthly-cost uint) (membership-type (string-ascii 30)))
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (> monthly-cost u0) err-invalid-amount)
    (asserts! (> (len membership-type) u0) err-invalid-input)
    
    ;; Create or update membership
    (map-set user-membership
      user
      {
        monthly-cost: monthly-cost,
        total-paid: monthly-cost,
        start-block: current-block,
        is-active: true,
        membership-type: membership-type
      }
    )
    
    ;; Initialize check-in record if not exists
    (if (is-none (map-get? user-check-ins user))
      (map-set user-check-ins
        user
        {
          total-visits: u0,
          total-workout-minutes: u0,
          last-check-in-block: u0,
          current-month-visits: u0
        }
      )
      true
    )
    
    ;; Initialize supplementary costs if not exists
    (if (is-none (map-get? supplementary-costs user))
      (map-set supplementary-costs
        user
        {
          parking-total: u0,
          supplements-total: u0,
          equipment-total: u0,
          other-total: u0
        }
      )
      true
    )
    
    ;; Update global stats
    (var-set total-memberships (+ (var-get total-memberships) u1))
    (var-set total-revenue (+ (var-get total-revenue) monthly-cost))
    
    (ok true)
  )
)

;; Record a membership payment
(define-public (pay-membership (amount uint))
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
      (payment-id (default-to u0 (map-get? user-payment-counter user)))
      (membership (unwrap! (map-get? user-membership user) err-no-membership))
    )
    ;; Validate inputs
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Record payment
    (map-set payment-history
      { user: user, payment-id: payment-id }
      {
        amount: amount,
        payment-type: "membership",
        block-height: current-block,
        timestamp: current-block
      }
    )
    
    ;; Update membership total
    (map-set user-membership
      user
      (merge membership { total-paid: (+ (get total-paid membership) amount) })
    )
    
    ;; Increment payment counter
    (map-set user-payment-counter user (+ payment-id u1))
    
    ;; Update global revenue
    (var-set total-revenue (+ (var-get total-revenue) amount))
    
    ;; Recalculate ROI
    (try! (calculate-roi user))
    
    (ok payment-id)
  )
)

;; Check in for a workout
(define-public (check-in (workout-type (string-ascii 50)) (duration-minutes uint))
  (let
    (
      (user tx-sender)
      (current-block stacks-block-height)
      (check-in-id (default-to u0 (map-get? user-check-in-counter user)))
      (check-ins (unwrap! (map-get? user-check-ins user) err-no-membership))
    )
    ;; Validate membership exists
    (asserts! (is-some (map-get? user-membership user)) err-no-membership)
    (asserts! (> duration-minutes u0) err-invalid-amount)
    
    ;; Log check-in
    (map-set check-in-log
      { user: user, check-in-id: check-in-id }
      {
        workout-type: workout-type,
        duration-minutes: duration-minutes,
        block-height: current-block,
        timestamp: current-block
      }
    )
    
    ;; Update check-in totals
    (map-set user-check-ins
      user
      {
        total-visits: (+ (get total-visits check-ins) u1),
        total-workout-minutes: (+ (get total-workout-minutes check-ins) duration-minutes),
        last-check-in-block: current-block,
        current-month-visits: (+ (get current-month-visits check-ins) u1)
      }
    )
    
    ;; Increment check-in counter
    (map-set user-check-in-counter user (+ check-in-id u1))
    
    ;; Update global check-ins
    (var-set total-check-ins (+ (var-get total-check-ins) u1))
    
    ;; Recalculate ROI
    (try! (calculate-roi user))
    
    (ok check-in-id)
  )
)

;; Add supplementary costs
(define-public (add-supplementary-cost (cost-type (string-ascii 20)) (amount uint))
  (let
    (
      (user tx-sender)
      (current-costs (default-to { parking-total: u0, supplements-total: u0, equipment-total: u0, other-total: u0 }
                      (map-get? supplementary-costs user)))
    )
    ;; Validate inputs
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Update appropriate cost category
    (map-set supplementary-costs
      user
      (if (is-eq cost-type "parking")
        (merge current-costs { parking-total: (+ (get parking-total current-costs) amount) })
        (if (is-eq cost-type "supplements")
          (merge current-costs { supplements-total: (+ (get supplements-total current-costs) amount) })
          (if (is-eq cost-type "equipment")
            (merge current-costs { equipment-total: (+ (get equipment-total current-costs) amount) })
            (merge current-costs { other-total: (+ (get other-total current-costs) amount) })
          )
        )
      )
    )
    
    ;; Recalculate ROI
    (try! (calculate-roi user))
    
    (ok true)
  )
)

;; Calculate and update ROI statistics
(define-public (calculate-roi (user principal))
  (let
    (
      (membership (unwrap! (map-get? user-membership user) err-no-membership))
      (check-ins (default-to { total-visits: u0, total-workout-minutes: u0, last-check-in-block: u0, current-month-visits: u0 }
                  (map-get? user-check-ins user)))
      (supp-costs (default-to { parking-total: u0, supplements-total: u0, equipment-total: u0, other-total: u0 }
                   (map-get? supplementary-costs user)))
      (total-paid (get total-paid membership))
      (total-visits (get total-visits check-ins))
      (total-costs (+ total-paid (+ (get parking-total supp-costs)
                                  (+ (get supplements-total supp-costs)
                                   (+ (get equipment-total supp-costs)
                                    (get other-total supp-costs))))))
      (cost-per-visit (if (> total-visits u0)
                       (/ total-costs total-visits)
                       u0))
      (utilization (get current-month-visits check-ins))
      (reality-score (calculate-reality-score utilization))
      (status (get-roi-status utilization))
    )
    ;; Update ROI stats
    (map-set user-roi-stats
      user
      {
        cost-per-visit: cost-per-visit,
        utilization-rate: utilization,
        reality-check-score: reality-score,
        status: status
      }
    )
    
    (ok { cost-per-visit: cost-per-visit, utilization-rate: utilization, reality-check-score: reality-score, status: status })
  )
)

;; read only functions

;; Get user's membership details
(define-read-only (get-membership (user principal))
  (ok (map-get? user-membership user))
)

;; Get user's check-in summary
(define-read-only (get-check-in-summary (user principal))
  (ok (map-get? user-check-ins user))
)

;; Get specific check-in details
(define-read-only (get-check-in-details (user principal) (check-in-id uint))
  (ok (map-get? check-in-log { user: user, check-in-id: check-in-id }))
)

;; Get payment details
(define-read-only (get-payment-details (user principal) (payment-id uint))
  (ok (map-get? payment-history { user: user, payment-id: payment-id }))
)

;; Get supplementary costs
(define-read-only (get-supplementary-costs (user principal))
  (ok (map-get? supplementary-costs user))
)

;; Get ROI statistics
(define-read-only (get-roi-stats (user principal))
  (ok (map-get? user-roi-stats user))
)

;; Calculate cost per workout
(define-read-only (calculate-cost-per-workout (user principal))
  (let
    (
      (membership (map-get? user-membership user))
      (check-ins (map-get? user-check-ins user))
      (supp-costs (default-to { parking-total: u0, supplements-total: u0, equipment-total: u0, other-total: u0 }
                   (map-get? supplementary-costs user)))
    )
    (match membership
      member-data
        (match check-ins
          checkin-data
            (let
              (
                (total-paid (get total-paid member-data))
                (total-visits (get total-visits checkin-data))
                (total-supp (+ (get parking-total supp-costs)
                             (+ (get supplements-total supp-costs)
                              (+ (get equipment-total supp-costs)
                               (get other-total supp-costs)))))
                (total-costs (+ total-paid total-supp))
              )
              (ok {
                total-costs: total-costs,
                total-visits: total-visits,
                cost-per-visit: (if (> total-visits u0)
                                 (/ total-costs total-visits)
                                 u0)
              })
            )
          (ok { total-costs: u0, total-visits: u0, cost-per-visit: u0 })
        )
      (ok { total-costs: u0, total-visits: u0, cost-per-visit: u0 })
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-memberships: (var-get total-memberships),
    total-check-ins: (var-get total-check-ins),
    total-revenue: (var-get total-revenue),
    average-visits-per-member: (if (> (var-get total-memberships) u0)
                                 (/ (var-get total-check-ins) (var-get total-memberships))
                                 u0)
  })
)

;; Check if user has good utilization
(define-read-only (has-good-utilization (user principal))
  (let
    (
      (check-ins (map-get? user-check-ins user))
    )
    (match check-ins
      data (ok (>= (get current-month-visits data) good-utilization-threshold))
      (ok false)
    )
  )
)

;; private functions

;; Calculate reality check score (0-100)
(define-private (calculate-reality-score (utilization uint))
  (if (>= utilization u20)
    u100
    (if (>= utilization u15)
      u80
      (if (>= utilization u12)
        u60
        (if (>= utilization u8)
          u40
          (if (>= utilization u4)
            u20
            u5
          )
        )
      )
    )
  )
)

;; Get ROI status string
(define-private (get-roi-status (utilization uint))
  (if (>= utilization u20)
    "Gym-Warrior"
    (if (>= utilization u15)
      "Dedicated"
      (if (>= utilization u12)
        "Decent"
        (if (>= utilization u8)
          "Sporadic"
          (if (>= utilization u4)
            "Occasional"
            "Wasting-Money"
          )
        )
      )
    )
  )
)

