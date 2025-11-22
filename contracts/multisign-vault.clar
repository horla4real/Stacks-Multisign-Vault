;; Multi-Signature Treasury Vault
;; Enterprise-grade treasury management with multi-signature approval

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u400))
(define-constant ERR_INVALID_THRESHOLD (err u401))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u402))
(define-constant ERR_ALREADY_APPROVED (err u403))
(define-constant ERR_INSUFFICIENT_APPROVALS (err u404))
(define-constant ERR_PROPOSAL_EXECUTED (err u405))
(define-constant ERR_INVALID_SIGNER (err u406))

(define-data-var vault-balance uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var signer-count uint u0)
(define-data-var approval-threshold uint u2)

(define-map signers principal bool)
(define-map proposals uint {
    proposer: principal,
    recipient: principal,
    amount: uint,
    description: (string-ascii 200),
    approvals: uint,
    executed: bool,
    created-at: uint
})

(define-map proposal-approvals { proposal-id: uint, signer: principal } bool)

;; Initialize vault with signers
(define-public (add-signer (signer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (is-none (map-get? signers signer)) ERR_INVALID_SIGNER)
        (map-set signers signer true)
        (var-set signer-count (+ (var-get signer-count) u1))
        (ok true)
    )
)

;; Remove signer
(define-public (remove-signer (signer principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (is-some (map-get? signers signer)) ERR_INVALID_SIGNER)
        (map-delete signers signer)
        (var-set signer-count (- (var-get signer-count) u1))
        (ok true)
    )
)

;; Update approval threshold
(define-public (set-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
        (asserts! (and (> new-threshold u0) (<= new-threshold (var-get signer-count))) ERR_INVALID_THRESHOLD)
        (var-set approval-threshold new-threshold)
        (ok true)
    )
)

;; Deposit funds into vault
(define-public (deposit (amount uint))
    (begin
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set vault-balance (+ (var-get vault-balance) amount))
        (ok true)
    )
)

;; Create withdrawal proposal
(define-public (propose-withdrawal (recipient principal) (amount uint) (description (string-ascii 200)))
    (let ((proposal-id (+ (var-get proposal-counter) u1)))
        (asserts! (default-to false (map-get? signers tx-sender)) ERR_NOT_AUTHORIZED)
        (asserts! (<= amount (var-get vault-balance)) ERR_NOT_AUTHORIZED)
        (map-set proposals proposal-id {
            proposer: tx-sender,
            recipient: recipient,
            amount: amount,
            description: description,
            approvals: u0,
            executed: false,
            created-at: stacks-block-height
        })
        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

;; Approve proposal
(define-public (approve-proposal (proposal-id uint))
    (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND)))
        (asserts! (default-to false (map-get? signers tx-sender)) ERR_NOT_AUTHORIZED)
        (asserts! (is-none (map-get? proposal-approvals { proposal-id: proposal-id, signer: tx-sender })) ERR_ALREADY_APPROVED)
        (asserts! (not (get executed proposal)) ERR_PROPOSAL_EXECUTED)
        (map-set proposal-approvals { proposal-id: proposal-id, signer: tx-sender } true)
        (map-set proposals proposal-id (merge proposal { approvals: (+ (get approvals proposal) u1) }))
        (ok true)
    )
)

;; Execute approved proposal
(define-public (execute-proposal (proposal-id uint))
    (let ((proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND)))
        (asserts! (default-to false (map-get? signers tx-sender)) ERR_NOT_AUTHORIZED)
        (asserts! (>= (get approvals proposal) (var-get approval-threshold)) ERR_INSUFFICIENT_APPROVALS)
        (asserts! (not (get executed proposal)) ERR_PROPOSAL_EXECUTED)
        (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))
        (map-set proposals proposal-id (merge proposal { executed: true }))
        (var-set vault-balance (- (var-get vault-balance) (get amount proposal)))
        (ok true)
    )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (is-signer (address principal))
    (default-to false (map-get? signers address))
)

(define-read-only (get-vault-balance)
    (var-get vault-balance)
)

(define-read-only (get-threshold)
    (var-get approval-threshold)
)

(define-read-only (has-approved (proposal-id uint) (signer principal))
    (default-to false (map-get? proposal-approvals { proposal-id: proposal-id, signer: signer }))
)