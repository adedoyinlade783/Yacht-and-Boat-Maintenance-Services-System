;; Equipment Inspection and Safety Compliance Contract
;; Manages equipment inspections and safety compliance tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-INSPECTION-NOT-FOUND (err u301))
(define-constant ERR-EQUIPMENT-NOT-FOUND (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-ALREADY-COMPLETED (err u304))
(define-constant ERR-INVALID-STATUS (err u305))

;; Data Variables
(define-data-var next-equipment-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var next-report-id uint u1)

;; Data Maps
(define-map vessel-equipment
  { equipment-id: uint }
  {
    vessel-id: uint,
    equipment-name: (string-ascii 50),
    equipment-type: (string-ascii 30),
    manufacturer: (string-ascii 50),
    model: (string-ascii 30),
    serial-number: (string-ascii 30),
    installation-date: uint,
    last-inspection: uint,
    next-inspection-due: uint,
    condition-status: (string-ascii 20),
    safety-critical: bool,
    created-at: uint
  }
)

(define-map inspections
  { inspection-id: uint }
  {
    equipment-id: uint,
    inspection-type: (string-ascii 30),
    scheduled-date: uint,
    inspector-principal: (optional principal),
    status: (string-ascii 20),
    priority: uint,
    compliance-required: bool,
    estimated-duration: uint,
    created-by: principal,
    created-at: uint
  }
)

(define-map inspection-reports
  { report-id: uint }
  {
    inspection-id: uint,
    inspector: principal,
    inspection-date: uint,
    condition-rating: uint,
    safety-status: (string-ascii 20),
    findings: (string-ascii 300),
    recommendations: (string-ascii 300),
    next-inspection-date: uint,
    compliance-status: (string-ascii 20),
    photos-hash: (optional (string-ascii 64)),
    certified: bool
  }
)

(define-map certified-inspectors
  { inspector: principal }
  {
    certification-number: (string-ascii 30),
    certification-type: (string-ascii 50),
    expiry-date: uint,
    issuing-authority: (string-ascii 50),
    active: bool
  }
)

;; Public Functions

;; Register equipment for vessel
(define-public (register-equipment
  (vessel-id uint)
  (equipment-name (string-ascii 50))
  (equipment-type (string-ascii 30))
  (manufacturer (string-ascii 50))
  (model (string-ascii 30))
  (serial-number (string-ascii 30))
  (safety-critical bool))
  (let ((equipment-id (var-get next-equipment-id)))
    (asserts! (> (len equipment-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len equipment-type) u0) ERR-INVALID-INPUT)

    (map-set vessel-equipment
      { equipment-id: equipment-id }
      {
        vessel-id: vessel-id,
        equipment-name: equipment-name,
        equipment-type: equipment-type,
        manufacturer: manufacturer,
        model: model,
        serial-number: serial-number,
        installation-date: block-height,
        last-inspection: u0,
        next-inspection-due: (+ block-height u365),
        condition-status: "new",
        safety-critical: safety-critical,
        created-at: block-height
      }
    )

    (var-set next-equipment-id (+ equipment-id u1))
    (ok equipment-id)
  )
)

;; Schedule inspection
(define-public (schedule-inspection
  (equipment-id uint)
  (inspection-type (string-ascii 30))
  (days-until-inspection uint)
  (priority uint)
  (compliance-required bool)
  (estimated-duration uint))
  (let ((inspection-id (var-get next-inspection-id))
        (equipment-info (unwrap! (map-get? vessel-equipment { equipment-id: equipment-id }) ERR-EQUIPMENT-NOT-FOUND)))

    (asserts! (> (len inspection-type) u0) ERR-INVALID-INPUT)
    (asserts! (< priority u6) ERR-INVALID-INPUT)
    (asserts! (> estimated-duration u0) ERR-INVALID-INPUT)

    (map-set inspections
      { inspection-id: inspection-id }
      {
        equipment-id: equipment-id,
        inspection-type: inspection-type,
        scheduled-date: (+ block-height days-until-inspection),
        inspector-principal: none,
        status: "scheduled",
        priority: priority,
        compliance-required: compliance-required,
        estimated-duration: estimated-duration,
        created-by: tx-sender,
        created-at: block-height
      }
    )

    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

;; Assign inspector
(define-public (assign-inspector (inspection-id uint) (inspector principal))
  (let ((inspection-info (unwrap! (map-get? inspections { inspection-id: inspection-id }) ERR-INSPECTION-NOT-FOUND)))
    (asserts! (is-eq (get status inspection-info) "scheduled") ERR-INVALID-STATUS)
    (asserts! (is-certified-inspector inspector) ERR-NOT-AUTHORIZED)

    (map-set inspections
      { inspection-id: inspection-id }
      (merge inspection-info {
        inspector-principal: (some inspector),
        status: "assigned"
      })
    )
    (ok true)
  )
)

;; Complete inspection and submit report
(define-public (complete-inspection
  (inspection-id uint)
  (condition-rating uint)
  (safety-status (string-ascii 20))
  (findings (string-ascii 300))
  (recommendations (string-ascii 300))
  (days-until-next-inspection uint)
  (compliance-status (string-ascii 20))
  (photos-hash (optional (string-ascii 64))))
  (let ((inspection-info (unwrap! (map-get? inspections { inspection-id: inspection-id }) ERR-INSPECTION-NOT-FOUND))
        (report-id (var-get next-report-id))
        (equipment-info (unwrap! (map-get? vessel-equipment { equipment-id: (get equipment-id inspection-info) }) ERR-EQUIPMENT-NOT-FOUND)))

    (asserts! (or
      (is-eq (some tx-sender) (get inspector-principal inspection-info))
      (is-certified-inspector tx-sender)
    ) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq (get status inspection-info) "completed")) ERR-ALREADY-COMPLETED)
    (asserts! (< condition-rating u6) ERR-INVALID-INPUT)

    ;; Update inspection status
    (map-set inspections
      { inspection-id: inspection-id }
      (merge inspection-info { status: "completed" })
    )

    ;; Create inspection report
    (map-set inspection-reports
      { report-id: report-id }
      {
        inspection-id: inspection-id,
        inspector: tx-sender,
        inspection-date: block-height,
        condition-rating: condition-rating,
        safety-status: safety-status,
        findings: findings,
        recommendations: recommendations,
        next-inspection-date: (+ block-height days-until-next-inspection),
        compliance-status: compliance-status,
        photos-hash: photos-hash,
        certified: (is-certified-inspector tx-sender)
      }
    )

    ;; Update equipment record
    (map-set vessel-equipment
      { equipment-id: (get equipment-id inspection-info) }
      (merge equipment-info {
        last-inspection: block-height,
        next-inspection-due: (+ block-height days-until-next-inspection),
        condition-status: safety-status
      })
    )

    (var-set next-report-id (+ report-id u1))
    (ok report-id)
  )
)

;; Register certified inspector
(define-public (register-inspector
  (certification-number (string-ascii 30))
  (certification-type (string-ascii 50))
  (days-until-expiry uint)
  (issuing-authority (string-ascii 50)))
  (begin
    (asserts! (> (len certification-number) u0) ERR-INVALID-INPUT)
    (asserts! (> (len certification-type) u0) ERR-INVALID-INPUT)
    (asserts! (> days-until-expiry u0) ERR-INVALID-INPUT)

    (map-set certified-inspectors
      { inspector: tx-sender }
      {
        certification-number: certification-number,
        certification-type: certification-type,
        expiry-date: (+ block-height days-until-expiry),
        issuing-authority: issuing-authority,
        active: true
      }
    )
    (ok true)
  )
)

;; Read-only functions

;; Check if inspector is certified
(define-read-only (is-certified-inspector (inspector principal))
  (match (map-get? certified-inspectors { inspector: inspector })
    cert-info (and
      (get active cert-info)
      (> (get expiry-date cert-info) block-height)
    )
    false
  )
)

;; Get equipment information
(define-read-only (get-equipment (equipment-id uint))
  (map-get? vessel-equipment { equipment-id: equipment-id })
)

;; Get inspection information
(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections { inspection-id: inspection-id })
)

;; Get inspection report
(define-read-only (get-inspection-report (report-id uint))
  (map-get? inspection-reports { report-id: report-id })
)

;; Get inspector certification
(define-read-only (get-inspector-certification (inspector principal))
  (map-get? certified-inspectors { inspector: inspector })
)

;; Get next equipment ID
(define-read-only (get-next-equipment-id)
  (var-get next-equipment-id)
)

;; Get next inspection ID
(define-read-only (get-next-inspection-id)
  (var-get next-inspection-id)
)

;; Get next report ID
(define-read-only (get-next-report-id)
  (var-get next-report-id)
)
