;; Title Inflation Adjuster Contract
;; Converts Senior++ to feelings of junior curiosity

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-level (err u202))
(define-constant err-already-exists (err u203))
(define-constant err-invalid-input (err u204))
(define-constant err-unauthorized (err u205))

;; Experience Level Mappings
(define-constant level-junior u1)
(define-constant level-mid u2)
(define-constant level-senior u3)
(define-constant level-staff u4)
(define-constant level-principal u5)
(define-constant level-distinguished u6)

;; Data Variables
(define-data-var title-counter uint u0)
(define-data-var total-inflation-score uint u0)
(define-data-var average-inflation-rate uint u0)
(define-data-var inflation-threshold uint u50)

;; Data Maps
(define-map title-registry
  { title-id: uint }
  {
    title-name: (string-ascii 200),
    normalized-level: uint,
    inflation-score: uint,
    industry: (string-ascii 50),
    submitter: principal,
    timestamp: uint,
    verification-count: uint,
    is-verified: bool
  }
)

(define-map title-lookup
  { title-name: (string-ascii 200) }
  { title-id: uint }
)

(define-map level-statistics
  { level: uint }
  {
    title-count: uint,
    average-inflation: uint,
    industry-spread: uint
  }
)

(define-map industry-inflation
  { industry: (string-ascii 50) }
  {
    total-titles: uint,
    average-inflation: uint,
    most-inflated-level: uint
  }
)

(define-map title-comparisons
  { title-id-1: uint, title-id-2: uint }
  {
    level-difference: int,
    inflation-difference: int,
    equivalence-score: uint
  }
)

(define-map user-submissions
  { user: principal }
  {
    total-submissions: uint,
    verified-submissions: uint,
    reputation: uint
  }
)

(define-map title-verifications
  { title-id: uint, verifier: principal }
  { verified: bool, timestamp: uint }
)

;; Read-Only Functions

(define-read-only (get-title-info (title-id uint))
  (ok (map-get? title-registry { title-id: title-id }))
)

(define-read-only (lookup-title-by-name (title-name (string-ascii 200)))
  (match (map-get? title-lookup { title-name: title-name })
    title-data (ok (map-get? title-registry { title-id: (get title-id title-data) }))
    (err err-not-found)
  )
)

(define-read-only (get-level-stats (level uint))
  (ok (map-get? level-statistics { level: level }))
)

(define-read-only (get-industry-inflation (industry (string-ascii 50)))
  (ok (map-get? industry-inflation { industry: industry }))
)

(define-read-only (get-title-comparison (title-id-1 uint) (title-id-2 uint))
  (ok (map-get? title-comparisons { title-id-1: title-id-1, title-id-2: title-id-2 }))
)

(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-submissions { user: user }))
)

(define-read-only (get-total-titles)
  (ok (var-get title-counter))
)

(define-read-only (get-average-inflation)
  (ok (var-get average-inflation-rate))
)

(define-read-only (calculate-normalized-level (title-id uint))
  (match (map-get? title-registry { title-id: title-id })
    title-data 
      (let
        (
          (base-level (get normalized-level title-data))
          (inflation (get inflation-score title-data))
        )
        (ok (if (> inflation u75)
              (if (> base-level u1) (- base-level u1) u1)
              base-level
            )
        )
      )
    (err err-not-found)
  )
)

(define-read-only (is-title-inflated (title-id uint))
  (match (map-get? title-registry { title-id: title-id })
    title-data (ok (> (get inflation-score title-data) (var-get inflation-threshold)))
    (err err-not-found)
  )
)

;; Public Functions

(define-public (register-title (title-name (string-ascii 200)) (normalized-level uint) (inflation-score uint) (industry (string-ascii 50)))
  (let
    (
      (new-title-id (+ (var-get title-counter) u1))
      (existing-title (map-get? title-lookup { title-name: title-name }))
      (user-stats (default-to
        { total-submissions: u0, verified-submissions: u0, reputation: u0 }
        (map-get? user-submissions { user: tx-sender })
      ))
    )
    (asserts! (is-none existing-title) err-already-exists)
    (asserts! (and (>= normalized-level level-junior) (<= normalized-level level-distinguished)) err-invalid-level)
    (asserts! (and (>= inflation-score u0) (<= inflation-score u100)) err-invalid-input)
    
    ;; Store title
    (map-set title-registry
      { title-id: new-title-id }
      {
        title-name: title-name,
        normalized-level: normalized-level,
        inflation-score: inflation-score,
        industry: industry,
        submitter: tx-sender,
        timestamp: stacks-block-height,
        verification-count: u0,
        is-verified: false
      }
    )
    
    ;; Create lookup entry
    (map-set title-lookup
      { title-name: title-name }
      { title-id: new-title-id }
    )
    
    ;; Update user stats
    (map-set user-submissions
      { user: tx-sender }
      {
        total-submissions: (+ (get total-submissions user-stats) u1),
        verified-submissions: (get verified-submissions user-stats),
        reputation: (+ (get reputation user-stats) u5)
      }
    )
    
    ;; Update global stats
    (var-set title-counter new-title-id)
    (update-global-inflation inflation-score)
    
    ;; Update level and industry statistics
    (update-level-stats normalized-level inflation-score)
    (update-industry-stats industry inflation-score normalized-level)
    
    (ok new-title-id)
  )
)

(define-public (verify-title (title-id uint))
  (let
    (
      (title-data (unwrap! (map-get? title-registry { title-id: title-id }) err-not-found))
      (existing-verification (map-get? title-verifications { title-id: title-id, verifier: tx-sender }))
    )
    (asserts! (is-none existing-verification) err-already-exists)
    
    ;; Record verification
    (map-set title-verifications
      { title-id: title-id, verifier: tx-sender }
      { verified: true, timestamp: stacks-block-height }
    )
    
    ;; Update title verification count
    (let
      (
        (new-verification-count (+ (get verification-count title-data) u1))
        (is-verified-now (>= new-verification-count u3))
      )
      (map-set title-registry
        { title-id: title-id }
        (merge title-data {
          verification-count: new-verification-count,
          is-verified: is-verified-now
        })
      )
      
      ;; Update submitter stats if newly verified
      (if (and is-verified-now (not (get is-verified title-data)))
        (match (map-get? user-submissions { user: (get submitter title-data) })
          user-stats
            (map-set user-submissions
              { user: (get submitter title-data) }
              (merge user-stats {
                verified-submissions: (+ (get verified-submissions user-stats) u1),
                reputation: (+ (get reputation user-stats) u20)
              })
            )
          true
        )
        true
      )
    )
    
    (ok true)
  )
)

(define-public (compare-titles (title-id-1 uint) (title-id-2 uint))
  (let
    (
      (title-1 (unwrap! (map-get? title-registry { title-id: title-id-1 }) err-not-found))
      (title-2 (unwrap! (map-get? title-registry { title-id: title-id-2 }) err-not-found))
      (level-diff (- (to-int (get normalized-level title-1)) (to-int (get normalized-level title-2))))
      (inflation-diff (- (to-int (get inflation-score title-1)) (to-int (get inflation-score title-2))))
    )
    (let
      (
        (equivalence (if (and (is-eq level-diff 0) (< (abs-int inflation-diff) 20))
                        u100
                        (if (is-eq level-diff 0)
                          u75
                          (if (< (abs-int level-diff) 2)
                            u50
                            u25
                          )
                        )
                     ))
      )
      (map-set title-comparisons
        { title-id-1: title-id-1, title-id-2: title-id-2 }
        {
          level-difference: level-diff,
          inflation-difference: inflation-diff,
          equivalence-score: equivalence
        }
      )
      
      (ok {
        level-difference: level-diff,
        inflation-difference: inflation-diff,
        equivalence-score: equivalence
      })
    )
  )
)

(define-public (update-inflation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (<= new-threshold u100) (>= new-threshold u0)) err-invalid-input)
    (var-set inflation-threshold new-threshold)
    (ok true)
  )
)

;; Private Functions

(define-private (update-global-inflation (inflation-score uint))
  (let
    (
      (current-total (var-get total-inflation-score))
      (current-count (var-get title-counter))
      (new-total (+ current-total inflation-score))
    )
    (var-set total-inflation-score new-total)
    (var-set average-inflation-rate (/ new-total current-count))
  )
)

(define-private (update-level-stats (level uint) (inflation uint))
  (let
    (
      (current-stats (default-to
        { title-count: u0, average-inflation: u0, industry-spread: u0 }
        (map-get? level-statistics { level: level })
      ))
      (new-count (+ (get title-count current-stats) u1))
      (new-avg (/ (+ (* (get average-inflation current-stats) (get title-count current-stats)) inflation) new-count))
    )
    (map-set level-statistics
      { level: level }
      {
        title-count: new-count,
        average-inflation: new-avg,
        industry-spread: (+ (get industry-spread current-stats) u1)
      }
    )
  )
)

(define-private (update-industry-stats (industry (string-ascii 50)) (inflation uint) (level uint))
  (let
    (
      (current-stats (default-to
        { total-titles: u0, average-inflation: u0, most-inflated-level: u0 }
        (map-get? industry-inflation { industry: industry })
      ))
      (new-count (+ (get total-titles current-stats) u1))
      (new-avg (/ (+ (* (get average-inflation current-stats) (get total-titles current-stats)) inflation) new-count))
    )
    (map-set industry-inflation
      { industry: industry }
      {
        total-titles: new-count,
        average-inflation: new-avg,
        most-inflated-level: (if (> inflation (get average-inflation current-stats)) level (get most-inflated-level current-stats))
      }
    )
  )
)

(define-private (abs-int (value int))
  (if (< value 0)
    (* value -1)
    value
  )
)

;; title: title-inflation-adjuster
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

