;; ContractGuard - Smart Contract Security Auditing Platform
;; A decentralized security auditing and verification platform for Clarity smart contracts

;; Constants
(define-constant PLATFORM_ADMIN tx-sender)
(define-constant ERR_ACCESS_DENIED (err u200))
(define-constant ERR_RECORD_NOT_FOUND (err u201))
(define-constant ERR_AUDITOR_EXISTS (err u202))
(define-constant ERR_INVALID_AUDITOR (err u203))

;; Data Variables
(define-data-var audit-counter uint u0)
(define-data-var audit-fee uint u1500000) ;; 1.5 STX in microSTX

;; Data Maps
(define-map security-audits
    { audit-id: uint }
    {
        audited-contract: principal,
        auditing-specialist: principal,
        audit-timestamp: uint,
        vulnerability-score: uint,
        vulnerabilities-found: uint,
        audit-report-hash: (string-ascii 64),
        is-peer-reviewed: bool
    }
)

(define-map registered-auditors
    { auditor-address: principal }
    {
        skill-level: uint,
        audit-count: uint,
        reviewed-audits: uint,
        auditor-active: bool
    }
)

(define-map contract-audit-tracker
    { audited-contract: principal }
    {
        latest-audit-id: uint,
        audit-history: uint,
        best-security-score: uint
    }
)

;; Authorization map for peer reviewers
(define-map peer-reviewers principal bool)

;; Public Functions

;; Register a new security auditor
(define-public (register-security-auditor)
    (let ((caller tx-sender))
        (asserts! (is-none (map-get? registered-auditors { auditor-address: caller })) ERR_AUDITOR_EXISTS)
        (map-set registered-auditors 
            { auditor-address: caller }
            {
                skill-level: u0,
                audit-count: u0,
                reviewed-audits: u0,
                auditor-active: true
            }
        )
        (ok true)
    )
)

;; Submit a contract security audit
(define-public (submit-security-audit (audited-contract principal) (vulnerability-score uint) (vulnerabilities-found uint) (audit-report-hash (string-ascii 64)))
    (let (
        (caller tx-sender)
        (new-audit-id (+ (var-get audit-counter) u1))
        (auditor-data (unwrap! (map-get? registered-auditors { auditor-address: caller }) ERR_INVALID_AUDITOR))
    )
        ;; Ensure auditor is registered and active
        (asserts! (get auditor-active auditor-data) ERR_INVALID_AUDITOR)
        
        ;; Pay audit fee
        (try! (stx-transfer? (var-get audit-fee) caller PLATFORM_ADMIN))
        
        ;; Create audit record
        (map-set security-audits
            { audit-id: new-audit-id }
            {
                audited-contract: audited-contract,
                auditing-specialist: caller,
                audit-timestamp: stacks-block-height,
                vulnerability-score: vulnerability-score,
                vulnerabilities-found: vulnerabilities-found,
                audit-report-hash: audit-report-hash,
                is-peer-reviewed: false
            }
        )
        
        ;; Update auditor statistics
        (map-set registered-auditors
            { auditor-address: caller }
            (merge auditor-data { audit-count: (+ (get audit-count auditor-data) u1) })
        )
        
        ;; Update contract audit tracking
        (let ((tracker-data (default-to 
                { latest-audit-id: u0, audit-history: u0, best-security-score: u100 }
                (map-get? contract-audit-tracker { audited-contract: audited-contract })
            )))
            (map-set contract-audit-tracker
                { audited-contract: audited-contract }
                {
                    latest-audit-id: new-audit-id,
                    audit-history: (+ (get audit-history tracker-data) u1),
                    best-security-score: (if (< vulnerability-score (get best-security-score tracker-data)) 
                                   vulnerability-score 
                                   (get best-security-score tracker-data))
                }
            )
        )
        
        ;; Update audit counter
        (var-set audit-counter new-audit-id)
        
        (ok new-audit-id)
    )
)

;; Peer review of security audit (only peer reviewers can review others' work)
(define-public (peer-review-audit (audit-id uint))
    (let (
        (caller tx-sender)
        (audit-record (unwrap! (map-get? security-audits { audit-id: audit-id }) ERR_RECORD_NOT_FOUND))
        (original-auditor (get auditing-specialist audit-record))
    )
        ;; Ensure caller is peer reviewer and not reviewing their own work
        (asserts! (default-to false (map-get? peer-reviewers caller)) ERR_ACCESS_DENIED)
        (asserts! (not (is-eq caller original-auditor)) ERR_ACCESS_DENIED)
        
        ;; Mark audit as peer reviewed
        (map-set security-audits
            { audit-id: audit-id }
            (merge audit-record { is-peer-reviewed: true })
        )
        
        ;; Update original auditor's skill level
        (let ((auditor-data (unwrap! (map-get? registered-auditors { auditor-address: original-auditor }) ERR_RECORD_NOT_FOUND)))
            (map-set registered-auditors
                { auditor-address: original-auditor }
                (merge auditor-data { 
                    reviewed-audits: (+ (get reviewed-audits auditor-data) u1),
                    skill-level: (+ (get skill-level auditor-data) u15)
                })
            )
        )
        
        (ok true)
    )
)

;; Admin function to authorize peer reviewers
(define-public (authorize-peer-reviewer (reviewer principal))
    (begin
        (asserts! (is-eq tx-sender PLATFORM_ADMIN) ERR_ACCESS_DENIED)
        (map-set peer-reviewers reviewer true)
        (ok true)
    )
)

;; Admin function to set audit fee
(define-public (update-audit-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender PLATFORM_ADMIN) ERR_ACCESS_DENIED)
        (var-set audit-fee new-fee)
        (ok true)
    )
)

;; Read-only Functions

;; Get audit details
(define-read-only (get-audit-details (audit-id uint))
    (map-get? security-audits { audit-id: audit-id })
)

;; Get auditor details
(define-read-only (get-auditor-profile (auditor-address principal))
    (map-get? registered-auditors { auditor-address: auditor-address })
)

;; Get contract audit summary
(define-read-only (get-contract-audit-summary (audited-contract principal))
    (map-get? contract-audit-tracker { audited-contract: audited-contract })
)

;; Get latest audit for a contract
(define-read-only (get-latest-contract-audit (audited-contract principal))
    (let ((tracker-data (map-get? contract-audit-tracker { audited-contract: audited-contract })))
        (match tracker-data
            summary (map-get? security-audits { audit-id: (get latest-audit-id summary) })
            none
        )
    )
)

;; Get current audit counter
(define-read-only (get-total-audit-count)
    (var-get audit-counter)
)

;; Get audit fee
(define-read-only (get-current-audit-fee)
    (var-get audit-fee)
)

;; Check if reviewer is authorized
(define-read-only (is-authorized-reviewer (reviewer principal))
    (default-to false (map-get? peer-reviewers reviewer))
)