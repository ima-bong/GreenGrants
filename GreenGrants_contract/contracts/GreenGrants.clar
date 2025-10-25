;; title: GreenGrants
;; version: 1.0.0
;; summary: Sustainability research funding protocol with project evaluation
;; description: A decentralized grant platform for sustainability research projects
;; with evaluation mechanisms and transparent funding distribution

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-already-evaluated (err u106))
(define-constant err-not-approved (err u107))
(define-constant err-already-funded (err u108))
(define-constant err-invalid-score (err u109))

;; Project status constants
(define-constant status-submitted u1)
(define-constant status-under-review u2)
(define-constant status-approved u3)
(define-constant status-rejected u4)
(define-constant status-funded u5)

;; data vars
(define-data-var project-nonce uint u0)
(define-data-var total-grants-distributed uint u0)
(define-data-var min-evaluation-score uint u70) ;; Minimum score of 70 to get approved

;; data maps
(define-map projects
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    researcher: principal,
    requested-amount: uint,
    status: uint,
    submission-block: uint,
    category: (string-ascii 50)
  }
)

(define-map evaluations
  uint
  {
    evaluator: principal,
    sustainability-score: uint,  ;; 0-100
    innovation-score: uint,      ;; 0-100
    feasibility-score: uint,     ;; 0-100
    impact-score: uint,          ;; 0-100
    total-score: uint,           ;; Average of all scores
    feedback: (string-ascii 300),
    evaluation-block: uint
  }
)

(define-map evaluators principal bool)

(define-map project-funding
  uint
  {
    amount-funded: uint,
    funding-block: uint,
    funder: principal
  }
)

;; Track researcher's projects
(define-map researcher-projects
  principal
  (list 50 uint)
)

;; read only functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (map-get? projects project-id)
)

;; Get evaluation details
(define-read-only (get-evaluation (project-id uint))
  (map-get? evaluations project-id)
)

;; Get funding details
(define-read-only (get-funding (project-id uint))
  (map-get? project-funding project-id)
)

;; Check if address is an evaluator
(define-read-only (is-evaluator (address principal))
  (default-to false (map-get? evaluators address))
)

;; Get total grants distributed
(define-read-only (get-total-grants-distributed)
  (var-get total-grants-distributed)
)

;; Get current project nonce
(define-read-only (get-project-nonce)
  (var-get project-nonce)
)

;; Get minimum evaluation score
(define-read-only (get-min-evaluation-score)
  (var-get min-evaluation-score)
)

;; Get projects by researcher
(define-read-only (get-researcher-projects (researcher principal))
  (default-to (list) (map-get? researcher-projects researcher))
)

;; public functions

;; Submit a new research project for grant consideration
(define-public (submit-project
    (title (string-ascii 100))
    (description (string-ascii 500))
    (requested-amount uint)
    (category (string-ascii 50)))
  (let
    (
      (project-id (+ (var-get project-nonce) u1))
      (researcher-project-list (default-to (list) (map-get? researcher-projects tx-sender)))
    )
    ;; Validate input
    (asserts! (> requested-amount u0) err-invalid-amount)

    ;; Create project
    (map-set projects project-id {
      title: title,
      description: description,
      researcher: tx-sender,
      requested-amount: requested-amount,
      status: status-submitted,
      submission-block: stacks-block-height,
      category: category
    })

    ;; Update project nonce
    (var-set project-nonce project-id)

    ;; Track researcher's projects
    (map-set researcher-projects
      tx-sender
      (unwrap-panic (as-max-len? (append researcher-project-list project-id) u50))
    )

    (ok project-id)
  )
)

;; Add an evaluator (only contract owner)
(define-public (add-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set evaluators evaluator true))
  )
)

;; Remove an evaluator (only contract owner)
(define-public (remove-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete evaluators evaluator))
  )
)

;; Evaluate a project (only evaluators)
(define-public (evaluate-project
    (project-id uint)
    (sustainability-score uint)
    (innovation-score uint)
    (feasibility-score uint)
    (impact-score uint)
    (feedback (string-ascii 300)))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
      (total-score (/ (+ sustainability-score innovation-score feasibility-score impact-score) u4))
    )
    ;; Validate evaluator
    (asserts! (is-evaluator tx-sender) err-unauthorized)

    ;; Check project hasn't been evaluated yet
    (asserts! (is-none (map-get? evaluations project-id)) err-already-evaluated)

    ;; Validate scores (0-100)
    (asserts! (<= sustainability-score u100) err-invalid-score)
    (asserts! (<= innovation-score u100) err-invalid-score)
    (asserts! (<= feasibility-score u100) err-invalid-score)
    (asserts! (<= impact-score u100) err-invalid-score)

    ;; Store evaluation
    (map-set evaluations project-id {
      evaluator: tx-sender,
      sustainability-score: sustainability-score,
      innovation-score: innovation-score,
      feasibility-score: feasibility-score,
      impact-score: impact-score,
      total-score: total-score,
      feedback: feedback,
      evaluation-block: stacks-block-height
    })

    ;; Update project status based on score
    (map-set projects project-id
      (merge project {
        status: (if (>= total-score (var-get min-evaluation-score))
                  status-approved
                  status-rejected)
      })
    )

    (ok total-score)
  )
)

;; Fund an approved project
(define-public (fund-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
      (requested-amount (get requested-amount project))
    )
    ;; Check project is approved
    (asserts! (is-eq (get status project) status-approved) err-not-approved)

    ;; Check project hasn't been funded yet
    (asserts! (is-none (map-get? project-funding project-id)) err-already-funded)

    ;; Transfer funds to researcher
    (try! (stx-transfer? requested-amount tx-sender (get researcher project)))

    ;; Record funding
    (map-set project-funding project-id {
      amount-funded: requested-amount,
      funding-block: stacks-block-height,
      funder: tx-sender
    })

    ;; Update project status
    (map-set projects project-id
      (merge project { status: status-funded })
    )

    ;; Update total grants distributed
    (var-set total-grants-distributed
      (+ (var-get total-grants-distributed) requested-amount)
    )

    (ok true)
  )
)

;; Update minimum evaluation score (only contract owner)
(define-public (update-min-evaluation-score (new-score uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-score u100) err-invalid-score)
    (ok (var-set min-evaluation-score new-score))
  )
)

;; Update project status to under review (only evaluators)
(define-public (set-project-under-review (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects project-id) err-not-found))
    )
    (asserts! (is-evaluator tx-sender) err-unauthorized)
    (asserts! (is-eq (get status project) status-submitted) err-unauthorized)

    (ok (map-set projects project-id
      (merge project { status: status-under-review })
    ))
  )
)

;; private functions

;; Calculate average of scores
(define-private (calculate-average (scores (list 4 uint)))
  (/ (fold + scores u0) (len scores))
)
