(define-map test-cases
  { case-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    priority: (string-ascii 20),
    status: (string-ascii 20),
    created-by: principal,
    created-at: uint
  }
)

(define-map defects
  { defect-id: uint }
  {
    case-id: uint,
    severity: (string-ascii 20),
    description: (string-ascii 500),
    reported-by: principal,
    reported-at: uint,
    resolved: bool
  }
)

(define-map automation-scripts
  { script-id: uint }
  {
    name: (string-ascii 100),
    test-case-id: uint,
    execution-count: uint,
    last-run: uint,
    owner: principal
  }
)

(define-data-var case-counter uint u0)
(define-data-var defect-counter uint u0)
(define-data-var script-counter uint u0)

(define-read-only (get-test-case (case-id uint))
  (map-get? test-cases { case-id: case-id })
)

(define-read-only (get-defect (defect-id uint))
  (map-get? defects { defect-id: defect-id })
)

(define-read-only (get-automation-script (script-id uint))
  (map-get? automation-scripts { script-id: script-id })
)

(define-public (create-test-case (title (string-ascii 100)) (description (string-ascii 500)) (priority (string-ascii 20)))
  (let
    (
      (new-case-id (+ (var-get case-counter) u1))
    )
    (map-set test-cases
      { case-id: new-case-id }
      {
        title: title,
        description: description,
        priority: priority,
        status: "pending",
        created-by: tx-sender,
        created-at: stacks-block-height
      }
    )
    (var-set case-counter new-case-id)
    (ok new-case-id)
  )
)

(define-public (report-defect (case-id uint) (severity (string-ascii 20)) (description (string-ascii 500)))
  (let
    (
      (new-defect-id (+ (var-get defect-counter) u1))
    )
    (map-set defects
      { defect-id: new-defect-id }
      {
        case-id: case-id,
        severity: severity,
        description: description,
        reported-by: tx-sender,
        reported-at: stacks-block-height,
        resolved: false
      }
    )
    (var-set defect-counter new-defect-id)
    (ok new-defect-id)
  )
)

(define-public (create-automation-script (name (string-ascii 100)) (test-case-id uint))
  (let
    (
      (new-script-id (+ (var-get script-counter) u1))
    )
    (map-set automation-scripts
      { script-id: new-script-id }
      {
        name: name,
        test-case-id: test-case-id,
        execution-count: u0,
        last-run: u0,
        owner: tx-sender
      }
    )
    (var-set script-counter new-script-id)
    (ok new-script-id)
  )
)

(define-public (update-test-status (case-id uint) (status (string-ascii 20)))
  (match (map-get? test-cases { case-id: case-id })
    test-case
      (begin
        (map-set test-cases
          { case-id: case-id }
          (merge test-case { status: status })
        )
        (ok true)
      )
    (err u404)
  )
)

(define-public (resolve-defect (defect-id uint))
  (match (map-get? defects { defect-id: defect-id })
    defect
      (begin
        (map-set defects
          { defect-id: defect-id }
          (merge defect { resolved: true })
        )
        (ok true)
      )
    (err u404)
  )
)

(define-public (execute-automation-script (script-id uint))
  (match (map-get? automation-scripts { script-id: script-id })
    script
      (begin
        (asserts! (is-eq (get owner script) tx-sender) (err u403))
        (map-set automation-scripts
          { script-id: script-id }
          (merge script {
            execution-count: (+ (get execution-count script) u1),
            last-run: stacks-block-height
          })
        )
        (ok true)
      )
    (err u404)
  )
)


;; title: qa-platform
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

