;; Mentor Advice Normalizer Contract
;; Aggregates conflicting wisdom into actionable confusion

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-confidence (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-rating (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var advice-counter uint u0)
(define-data-var total-confidence-score uint u0)
(define-data-var active-advice-count uint u0)
(define-data-var consensus-threshold uint u70)

;; Data Maps
(define-map advice-registry
  { advice-id: uint }
  {
    mentor: principal,
    advice-text: (string-ascii 500),
    confidence-score: uint,
    category: (string-ascii 50),
    timestamp: uint,
    upvotes: uint,
    downvotes: uint,
    is-active: bool
  }
)

(define-map mentor-stats
  { mentor: principal }
  {
    total-advice: uint,
    average-confidence: uint,
    reputation-score: uint,
    last-submission: uint
  }
)

(define-map advice-ratings
  { advice-id: uint, rater: principal }
  { rating: uint, timestamp: uint }
)

(define-map category-consensus
  { category: (string-ascii 50) }
  {
    total-advice: uint,
    average-confidence: uint,
    consensus-level: uint
  }
)

(define-map conflicting-advice-pairs
  { advice-id-1: uint, advice-id-2: uint }
  { conflict-score: uint, resolution-status: bool }
)

;; Read-Only Functions

(define-read-only (get-advice (advice-id uint))
  (ok (map-get? advice-registry { advice-id: advice-id }))
)

(define-read-only (get-mentor-stats (mentor principal))
  (ok (map-get? mentor-stats { mentor: mentor }))
)

(define-read-only (get-advice-rating (advice-id uint) (rater principal))
  (ok (map-get? advice-ratings { advice-id: advice-id, rater: rater }))
)

(define-read-only (get-category-consensus (category (string-ascii 50)))
  (ok (map-get? category-consensus { category: category }))
)

(define-read-only (get-total-advice-count)
  (ok (var-get advice-counter))
)

(define-read-only (get-active-advice-count)
  (ok (var-get active-advice-count))
)

(define-read-only (get-consensus-threshold)
  (ok (var-get consensus-threshold))
)

(define-read-only (calculate-overall-consensus)
  (let
    (
      (total-count (var-get active-advice-count))
      (total-score (var-get total-confidence-score))
    )
    (if (> total-count u0)
      (ok (/ total-score total-count))
      (ok u0)
    )
  )
)

(define-read-only (get-conflict-status (advice-id-1 uint) (advice-id-2 uint))
  (ok (map-get? conflicting-advice-pairs { advice-id-1: advice-id-1, advice-id-2: advice-id-2 }))
)

;; Public Functions

(define-public (submit-advice (advice-text (string-ascii 500)) (confidence-score uint) (category (string-ascii 50)))
  (let
    (
      (new-advice-id (+ (var-get advice-counter) u1))
      (current-mentor-stats (default-to 
        { total-advice: u0, average-confidence: u0, reputation-score: u0, last-submission: u0 }
        (map-get? mentor-stats { mentor: tx-sender })
      ))
    )
    (asserts! (and (>= confidence-score u0) (<= confidence-score u100)) err-invalid-confidence)
    
    ;; Store advice
    (map-set advice-registry
      { advice-id: new-advice-id }
      {
        mentor: tx-sender,
        advice-text: advice-text,
        confidence-score: confidence-score,
        category: category,
        timestamp: stacks-block-height,
        upvotes: u0,
        downvotes: u0,
        is-active: true
      }
    )
    
    ;; Update mentor stats
    (map-set mentor-stats
      { mentor: tx-sender }
      {
        total-advice: (+ (get total-advice current-mentor-stats) u1),
        average-confidence: (/ (+ (* (get average-confidence current-mentor-stats) (get total-advice current-mentor-stats)) confidence-score) (+ (get total-advice current-mentor-stats) u1)),
        reputation-score: (+ (get reputation-score current-mentor-stats) u10),
        last-submission: stacks-block-height
      }
    )
    
    ;; Update global stats
    (var-set advice-counter new-advice-id)
    (var-set active-advice-count (+ (var-get active-advice-count) u1))
    (var-set total-confidence-score (+ (var-get total-confidence-score) confidence-score))
    
    ;; Update category consensus
    (update-category-stats category confidence-score)
    
    (ok new-advice-id)
  )
)

(define-public (rate-advice (advice-id uint) (rating uint))
  (let
    (
      (advice-data (unwrap! (map-get? advice-registry { advice-id: advice-id }) err-not-found))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (get is-active advice-data) err-not-found)
    
    ;; Store rating
    (map-set advice-ratings
      { advice-id: advice-id, rater: tx-sender }
      { rating: rating, timestamp: stacks-block-height }
    )
    
    ;; Update advice votes
    (if (>= rating u4)
      (map-set advice-registry
        { advice-id: advice-id }
        (merge advice-data { upvotes: (+ (get upvotes advice-data) u1) })
      )
      (map-set advice-registry
        { advice-id: advice-id }
        (merge advice-data { downvotes: (+ (get downvotes advice-data) u1) })
      )
    )
    
    (ok true)
  )
)

(define-public (mark-conflict (advice-id-1 uint) (advice-id-2 uint) (conflict-score uint))
  (let
    (
      (advice-1 (unwrap! (map-get? advice-registry { advice-id: advice-id-1 }) err-not-found))
      (advice-2 (unwrap! (map-get? advice-registry { advice-id: advice-id-2 }) err-not-found))
    )
    (asserts! (and (<= conflict-score u100) (>= conflict-score u0)) err-invalid-confidence)
    
    (map-set conflicting-advice-pairs
      { advice-id-1: advice-id-1, advice-id-2: advice-id-2 }
      { conflict-score: conflict-score, resolution-status: false }
    )
    
    (ok true)
  )
)

(define-public (resolve-conflict (advice-id-1 uint) (advice-id-2 uint))
  (let
    (
      (conflict-data (unwrap! (map-get? conflicting-advice-pairs { advice-id-1: advice-id-1, advice-id-2: advice-id-2 }) err-not-found))
    )
    (map-set conflicting-advice-pairs
      { advice-id-1: advice-id-1, advice-id-2: advice-id-2 }
      (merge conflict-data { resolution-status: true })
    )
    
    (ok true)
  )
)

(define-public (deactivate-advice (advice-id uint))
  (let
    (
      (advice-data (unwrap! (map-get? advice-registry { advice-id: advice-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get mentor advice-data)) (is-eq tx-sender contract-owner)) err-unauthorized)
    (asserts! (get is-active advice-data) err-not-found)
    
    (map-set advice-registry
      { advice-id: advice-id }
      (merge advice-data { is-active: false })
    )
    
    (var-set active-advice-count (- (var-get active-advice-count) u1))
    (var-set total-confidence-score (- (var-get total-confidence-score) (get confidence-score advice-data)))
    
    (ok true)
  )
)

(define-public (update-consensus-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (<= new-threshold u100) (>= new-threshold u0)) err-invalid-confidence)
    (var-set consensus-threshold new-threshold)
    (ok true)
  )
)

;; Private Functions

(define-private (update-category-stats (category (string-ascii 50)) (confidence uint))
  (let
    (
      (current-stats (default-to
        { total-advice: u0, average-confidence: u0, consensus-level: u0 }
        (map-get? category-consensus { category: category })
      ))
      (new-total (+ (get total-advice current-stats) u1))
      (new-average (/ (+ (* (get average-confidence current-stats) (get total-advice current-stats)) confidence) new-total))
    )
    (map-set category-consensus
      { category: category }
      {
        total-advice: new-total,
        average-confidence: new-average,
        consensus-level: (if (>= new-average (var-get consensus-threshold)) u1 u0)
      }
    )
  )
)

;; title: mentor-advice-normalizer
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

