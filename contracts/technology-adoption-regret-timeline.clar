;; Technology Adoption Regret Timeline Contract
;; Chronicles the journey from excitement to regret in technology adoption
;; Weeks until you realize the hot new framework was a mistake: usually 3

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-regretted (err u202))
(define-constant err-invalid-timestamp (err u203))
(define-constant err-adoption-not-found (err u204))
(define-constant err-invalid-category (err u205))
(define-constant err-regret-before-adoption (err u206))

;; Technology categories
(define-constant category-framework u1)
(define-constant category-database u2)
(define-constant category-language u3)
(define-constant category-cloud-service u4)
(define-constant category-build-tool u5)
(define-constant category-testing-tool u6)
(define-constant category-blockchain u7)
(define-constant category-ai-ml u8)

;; Time constants (in blocks, approximate)
(define-constant blocks-per-day u144)
(define-constant blocks-per-week u1008)
(define-constant typical-regret-threshold u3024) ;; ~3 weeks

;; Data Variables
(define-data-var adoption-nonce uint u0)
(define-data-var total-adoptions uint u0)
(define-data-var total-regrets uint u0)
(define-data-var average-regret-time uint u0)
(define-data-var fastest-regret-time uint u999999)

;; Data Maps

;; Store technology adoption records
(define-map adoptions
  { adoption-id: uint }
  {
    adopter: principal,
    technology-name: (string-ascii 128),
    category: uint,
    adoption-timestamp: uint,
    adoption-reason: (string-ascii 256),
    expected-benefit: (string-ascii 256),
    has-regret: bool,
    regret-timestamp: (optional uint),
    regret-reason: (optional (string-ascii 256)),
    time-to-regret: (optional uint)
  }
)

;; Track adoptions by user
(define-map user-adoptions
  { user: principal, adoption-index: uint }
  { adoption-id: uint }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-adoptions: uint,
    total-regrets: uint,
    average-regret-time: uint,
    regret-rate: uint,
    fastest-regret: uint
  }
)

;; Category statistics
(define-map category-stats
  { category: uint }
  {
    total-adoptions: uint,
    total-regrets: uint,
    average-regret-time: uint,
    regret-rate: uint
  }
)

;; Technology-specific tracking
(define-map technology-stats
  { technology-hash: (buff 32) }
  {
    technology-name: (string-ascii 128),
    adoption-count: uint,
    regret-count: uint,
    average-regret-time: uint,
    regret-rate: uint
  }
)

;; Regret timeline milestones
(define-map regret-milestones
  { milestone-id: uint }
  {
    adoption-id: uint,
    time-to-regret: uint,
    technology: (string-ascii 128),
    adopter: principal
  }
)

;; Private Functions

;; Calculate time difference between two block heights
(define-private (calculate-time-difference (start uint) (end uint))
  (if (>= end start)
    (- end start)
    u0
  )
)

;; Update category statistics when regret is recorded
(define-private (update-category-stats (category uint) (time-to-regret uint))
  (match (map-get? category-stats { category: category })
    stats
      (let
        (
          (new-regret-count (+ (get total-regrets stats) u1))
          (new-avg-time (/ (+ (* (get average-regret-time stats) (get total-regrets stats)) time-to-regret) new-regret-count))
        )
        (map-set category-stats { category: category }
          (merge stats {
            total-regrets: new-regret-count,
            average-regret-time: new-avg-time,
            regret-rate: (/ (* new-regret-count u100) (get total-adoptions stats))
          })
        )
        true
      )
    false
  )
)

;; Hash technology name for mapping
(define-private (hash-technology-name (name (string-ascii 128)))
  (keccak256 (unwrap-panic (to-consensus-buff? name)))
)

;; Public Functions

;; Record a new technology adoption
(define-public (record-adoption
  (technology-name (string-ascii 128))
  (category uint)
  (adoption-reason (string-ascii 256))
  (expected-benefit (string-ascii 256)))
  (let
    (
      (new-adoption-id (+ (var-get adoption-nonce) u1))
      (current-time stacks-block-height)
      (tech-hash (hash-technology-name technology-name))
      (user-adoption-count (default-to u0 
        (get total-adoptions (map-get? user-stats { user: tx-sender }))))
    )
    ;; Validate category
    (asserts! (and (>= category u1) (<= category u8)) err-invalid-category)
    
    ;; Store adoption record
    (map-set adoptions
      { adoption-id: new-adoption-id }
      {
        adopter: tx-sender,
        technology-name: technology-name,
        category: category,
        adoption-timestamp: current-time,
        adoption-reason: adoption-reason,
        expected-benefit: expected-benefit,
        has-regret: false,
        regret-timestamp: none,
        regret-reason: none,
        time-to-regret: none
      }
    )
    
    ;; Link adoption to user
    (map-set user-adoptions
      { user: tx-sender, adoption-index: user-adoption-count }
      { adoption-id: new-adoption-id }
    )
    
    ;; Update user statistics
    (match (map-get? user-stats { user: tx-sender })
      stats
        (map-set user-stats { user: tx-sender }
          (merge stats { total-adoptions: (+ (get total-adoptions stats) u1) })
        )
      (map-set user-stats { user: tx-sender }
        {
          total-adoptions: u1,
          total-regrets: u0,
          average-regret-time: u0,
          regret-rate: u0,
          fastest-regret: u999999
        }
      )
    )
    
    ;; Update category statistics
    (match (map-get? category-stats { category: category })
      stats
        (map-set category-stats { category: category }
          (merge stats { total-adoptions: (+ (get total-adoptions stats) u1) })
        )
      (map-set category-stats { category: category }
        {
          total-adoptions: u1,
          total-regrets: u0,
          average-regret-time: u0,
          regret-rate: u0
        }
      )
    )
    
    ;; Update technology statistics
    (match (map-get? technology-stats { technology-hash: tech-hash })
      stats
        (map-set technology-stats { technology-hash: tech-hash }
          (merge stats { adoption-count: (+ (get adoption-count stats) u1) })
        )
      (map-set technology-stats { technology-hash: tech-hash }
        {
          technology-name: technology-name,
          adoption-count: u1,
          regret-count: u0,
          average-regret-time: u0,
          regret-rate: u0
        }
      )
    )
    
    ;; Update global statistics
    (var-set adoption-nonce new-adoption-id)
    (var-set total-adoptions (+ (var-get total-adoptions) u1))
    
    (ok new-adoption-id)
  )
)

;; Record regret for a technology adoption
(define-public (record-regret
  (adoption-id uint)
  (regret-reason (string-ascii 256)))
  (let
    (
      (adoption (unwrap! (map-get? adoptions { adoption-id: adoption-id }) err-adoption-not-found))
      (current-time stacks-block-height)
      (time-to-regret (calculate-time-difference (get adoption-timestamp adoption) current-time))
      (tech-hash (hash-technology-name (get technology-name adoption)))
    )
    ;; Validate: must be the adopter
    (asserts! (is-eq tx-sender (get adopter adoption)) err-owner-only)
    
    ;; Validate: hasn't already expressed regret
    (asserts! (not (get has-regret adoption)) err-already-regretted)
    
    ;; Validate: regret timestamp is after adoption
    (asserts! (>= current-time (get adoption-timestamp adoption)) err-regret-before-adoption)
    
    ;; Update adoption record with regret
    (map-set adoptions
      { adoption-id: adoption-id }
      (merge adoption {
        has-regret: true,
        regret-timestamp: (some current-time),
        regret-reason: (some regret-reason),
        time-to-regret: (some time-to-regret)
      })
    )
    
    ;; Update user statistics
    (match (map-get? user-stats { user: tx-sender })
      stats
        (let
          (
            (new-regret-count (+ (get total-regrets stats) u1))
            (new-avg-time (/ (+ (* (get average-regret-time stats) (get total-regrets stats)) time-to-regret) new-regret-count))
            (new-fastest (if (< time-to-regret (get fastest-regret stats)) time-to-regret (get fastest-regret stats)))
          )
          (map-set user-stats { user: tx-sender }
            (merge stats {
              total-regrets: new-regret-count,
              average-regret-time: new-avg-time,
              regret-rate: (/ (* new-regret-count u100) (get total-adoptions stats)),
              fastest-regret: new-fastest
            })
          )
        )
      false
    )
    
    ;; Update category statistics
    (update-category-stats (get category adoption) time-to-regret)
    
    ;; Update technology statistics
    (match (map-get? technology-stats { technology-hash: tech-hash })
      stats
        (let
          (
            (new-regret-count (+ (get regret-count stats) u1))
            (new-avg-time (/ (+ (* (get average-regret-time stats) (get regret-count stats)) time-to-regret) new-regret-count))
          )
          (map-set technology-stats { technology-hash: tech-hash }
            (merge stats {
              regret-count: new-regret-count,
              average-regret-time: new-avg-time,
              regret-rate: (/ (* new-regret-count u100) (get adoption-count stats))
            })
          )
        )
      false
    )
    
    ;; Update global statistics
    (let
      (
        (new-total-regrets (+ (var-get total-regrets) u1))
        (current-avg (var-get average-regret-time))
        (current-total (var-get total-regrets))
        (new-avg (/ (+ (* current-avg current-total) time-to-regret) new-total-regrets))
      )
      (var-set total-regrets new-total-regrets)
      (var-set average-regret-time new-avg)
      (if (< time-to-regret (var-get fastest-regret-time))
        (var-set fastest-regret-time time-to-regret)
        false
      )
    )
    
    (ok time-to-regret)
  )
)

;; Read-only Functions

;; Get adoption details
(define-read-only (get-adoption (adoption-id uint))
  (map-get? adoptions { adoption-id: adoption-id })
)

;; Get user adoption by index
(define-read-only (get-user-adoption (user principal) (adoption-index uint))
  (map-get? user-adoptions { user: user, adoption-index: adoption-index })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get category statistics
(define-read-only (get-category-stats (category uint))
  (map-get? category-stats { category: category })
)

;; Get technology statistics by name
(define-read-only (get-technology-stats (technology-name (string-ascii 128)))
  (map-get? technology-stats { technology-hash: (hash-technology-name technology-name) })
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-adoptions: (var-get total-adoptions),
    total-regrets: (var-get total-regrets),
    average-regret-time: (var-get average-regret-time),
    fastest-regret-time: (var-get fastest-regret-time),
    regret-rate: (if (> (var-get total-adoptions) u0)
      (/ (* (var-get total-regrets) u100) (var-get total-adoptions))
      u0)
  })
)

;; Get adoption count
(define-read-only (get-adoption-count)
  (ok (var-get adoption-nonce))
)

;; Check if adoption exists
(define-read-only (adoption-exists (adoption-id uint))
  (is-some (map-get? adoptions { adoption-id: adoption-id }))
)

;; Check if regret time is typical (around 3 weeks)
(define-read-only (is-typical-regret-time (time-to-regret uint))
  (and 
    (>= time-to-regret (* typical-regret-threshold u9 (/ u1 u10)))
    (<= time-to-regret (* typical-regret-threshold u11 (/ u1 u10)))
  )
)

;; title: technology-adoption-regret-timeline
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

