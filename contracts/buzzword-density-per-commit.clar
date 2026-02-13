;; Buzzword Density Per Commit Contract
;; Tracks and scores commits based on their buzzword content
;; AI-powered serverless ML pipeline for a contact form

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-buzzword-count (err u102))
(define-constant err-commit-exists (err u103))
(define-constant err-invalid-project (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-invalid-score (err u106))

;; Maximum buzzword count per commit (reasonable upper limit)
(define-constant max-buzzword-count u1000)

;; Scoring multipliers for different buzzword categories
(define-constant ai-ml-multiplier u5)
(define-constant blockchain-multiplier u4)
(define-constant cloud-multiplier u3)
(define-constant framework-multiplier u2)
(define-constant general-multiplier u1)

;; Data Variables
(define-data-var commit-nonce uint u0)
(define-data-var project-nonce uint u0)
(define-data-var total-buzzwords-tracked uint u0)
(define-data-var highest-density-score uint u0)

;; Data Maps

;; Store commit information with buzzword metrics
(define-map commits
  { commit-id: uint }
  {
    submitter: principal,
    project-id: uint,
    commit-message: (string-ascii 256),
    buzzword-count: uint,
    density-score: uint,
    timestamp: uint,
    ai-ml-count: uint,
    blockchain-count: uint,
    cloud-count: uint,
    framework-count: uint
  }
)

;; Map commits to projects
(define-map project-commits
  { project-id: uint, commit-index: uint }
  { commit-id: uint }
)

;; Track project statistics
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 128),
    total-commits: uint,
    total-buzzwords: uint,
    average-density: uint,
    highest-density: uint,
    created-at: uint
  }
)

;; Leaderboard tracking - top buzzword density scores
(define-map leaderboard
  { rank: uint }
  {
    commit-id: uint,
    density-score: uint,
    submitter: principal
  }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-commits: uint,
    total-buzzwords: uint,
    average-density: uint,
    projects-count: uint
  }
)

;; Private Functions

;; Calculate density score based on buzzword counts and categories
(define-private (calculate-density-score 
  (ai-ml uint) 
  (blockchain uint) 
  (cloud uint) 
  (framework uint) 
  (general uint))
  (+ 
    (* ai-ml ai-ml-multiplier)
    (* blockchain blockchain-multiplier)
    (* cloud cloud-multiplier)
    (* framework framework-multiplier)
    (* general general-multiplier)
  )
)

;; Update leaderboard if score qualifies
(define-private (update-leaderboard (commit-id uint) (score uint) (submitter principal))
  (let
    (
      (current-highest (var-get highest-density-score))
    )
    (if (> score current-highest)
      (begin
        (var-set highest-density-score score)
        (map-set leaderboard { rank: u1 } 
          { commit-id: commit-id, density-score: score, submitter: submitter })
        true
      )
      false
    )
  )
)

;; Public Functions

;; Create a new project
(define-public (create-project (project-name (string-ascii 128)))
  (let
    (
      (new-project-id (+ (var-get project-nonce) u1))
      (current-time stacks-block-height)
    )
    (map-set projects
      { project-id: new-project-id }
      {
        owner: tx-sender,
        project-name: project-name,
        total-commits: u0,
        total-buzzwords: u0,
        average-density: u0,
        highest-density: u0,
        created-at: current-time
      }
    )
    (var-set project-nonce new-project-id)
    (ok new-project-id)
  )
)

;; Submit a commit with detailed buzzword categorization
(define-public (submit-commit-detailed
  (project-id uint)
  (commit-message (string-ascii 256))
  (ai-ml-count uint)
  (blockchain-count uint)
  (cloud-count uint)
  (framework-count uint)
  (general-count uint))
  (let
    (
      (new-commit-id (+ (var-get commit-nonce) u1))
      (total-buzzwords (+ ai-ml-count (+ blockchain-count (+ cloud-count (+ framework-count general-count)))))
      (density-score (calculate-density-score ai-ml-count blockchain-count cloud-count framework-count general-count))
      (current-time stacks-block-height)
      (project-data (unwrap! (map-get? projects { project-id: project-id }) err-invalid-project))
      (current-commits (get total-commits project-data))
    )
    ;; Validate inputs
    (asserts! (<= total-buzzwords max-buzzword-count) err-invalid-buzzword-count)
    
    ;; Store commit data
    (map-set commits
      { commit-id: new-commit-id }
      {
        submitter: tx-sender,
        project-id: project-id,
        commit-message: commit-message,
        buzzword-count: total-buzzwords,
        density-score: density-score,
        timestamp: current-time,
        ai-ml-count: ai-ml-count,
        blockchain-count: blockchain-count,
        cloud-count: cloud-count,
        framework-count: framework-count
      }
    )
    
    ;; Link commit to project
    (map-set project-commits
      { project-id: project-id, commit-index: current-commits }
      { commit-id: new-commit-id }
    )
    
    ;; Update project statistics
    (map-set projects
      { project-id: project-id }
      (merge project-data {
        total-commits: (+ current-commits u1),
        total-buzzwords: (+ (get total-buzzwords project-data) total-buzzwords),
        average-density: (/ (+ (* (get average-density project-data) current-commits) density-score) (+ current-commits u1)),
        highest-density: (if (> density-score (get highest-density project-data)) density-score (get highest-density project-data))
      })
    )
    
    ;; Update user statistics
    (match (map-get? user-stats { user: tx-sender })
      user-data
        (map-set user-stats { user: tx-sender }
          (merge user-data {
            total-commits: (+ (get total-commits user-data) u1),
            total-buzzwords: (+ (get total-buzzwords user-data) total-buzzwords),
            average-density: (/ (+ (* (get average-density user-data) (get total-commits user-data)) density-score) (+ (get total-commits user-data) u1))
          })
        )
      (map-set user-stats { user: tx-sender }
        {
          total-commits: u1,
          total-buzzwords: total-buzzwords,
          average-density: density-score,
          projects-count: u1
        }
      )
    )
    
    ;; Update global statistics
    (var-set commit-nonce new-commit-id)
    (var-set total-buzzwords-tracked (+ (var-get total-buzzwords-tracked) total-buzzwords))
    
    ;; Update leaderboard
    (update-leaderboard new-commit-id density-score tx-sender)
    
    (ok new-commit-id)
  )
)

;; Simplified submit function for general use
(define-public (submit-commit
  (project-id uint)
  (commit-message (string-ascii 256))
  (buzzword-count uint))
  (submit-commit-detailed project-id commit-message u0 u0 u0 u0 buzzword-count)
)

;; Read-only Functions

;; Get commit details
(define-read-only (get-commit (commit-id uint))
  (map-get? commits { commit-id: commit-id })
)

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

;; Get project commit by index
(define-read-only (get-project-commit (project-id uint) (commit-index uint))
  (map-get? project-commits { project-id: project-id, commit-index: commit-index })
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

;; Get leaderboard entry
(define-read-only (get-leaderboard-entry (rank uint))
  (map-get? leaderboard { rank: rank })
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-commits: (var-get commit-nonce),
    total-projects: (var-get project-nonce),
    total-buzzwords: (var-get total-buzzwords-tracked),
    highest-density: (var-get highest-density-score)
  })
)

;; Get current commit nonce
(define-read-only (get-commit-count)
  (ok (var-get commit-nonce))
)

;; Get current project nonce
(define-read-only (get-project-count)
  (ok (var-get project-nonce))
)

;; Check if commit exists
(define-read-only (commit-exists (commit-id uint))
  (is-some (map-get? commits { commit-id: commit-id }))
)

;; Check if project exists
(define-read-only (project-exists (project-id uint))
  (is-some (map-get? projects { project-id: project-id }))
)

;; title: buzzword-density-per-commit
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

