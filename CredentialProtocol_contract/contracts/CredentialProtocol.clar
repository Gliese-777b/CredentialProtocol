;; CredentialProtocol
;; Skill attestation protocol for competency certification and professional capability recognition
;; Features: Staked validator networks and reputation accumulation scoring

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-validator (err u101))
(define-constant err-insufficient-stake (err u102))
(define-constant err-credential-not-found (err u103))
(define-constant err-already-attested (err u104))
(define-constant err-invalid-skill (err u105))
(define-constant err-not-authorized (err u106))
(define-constant err-already-validator (err u107))
(define-constant err-validator-not-found (err u108))
(define-constant err-insufficient-reputation (err u109))

;; Minimum stake required to become a validator (100 STX)
(define-constant min-validator-stake u100000000)

;; Reputation thresholds
(define-constant reputation-threshold-bronze u100)
(define-constant reputation-threshold-silver u500)
(define-constant reputation-threshold-gold u1000)

;; Data Variables
(define-data-var credential-nonce uint u0)
(define-data-var skill-nonce uint u0)
(define-data-var total-validators uint u0)

;; Data Maps

;; Validator registry with stake and reputation
(define-map validators
  principal
  {
    stake: uint,
    reputation: uint,
    total-attestations: uint,
    active: bool,
    joined-at: uint
  }
)

;; Skills registry
(define-map skills
  uint  ;; skill-id
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    created-by: principal,
    active: bool
  }
)

;; Credentials issued to users
(define-map credentials
  uint  ;; credential-id
  {
    holder: principal,
    skill-id: uint,
    issuer: principal,
    attestations: uint,
    issued-at: uint,
    verified: bool
  }
)

;; Track attestations by validators for credentials
(define-map attestations
  { credential-id: uint, validator: principal }
  {
    attested: bool,
    timestamp: uint
  }
)

;; User reputation scores
(define-map user-reputation
  principal
  {
    total-credentials: uint,
    verified-credentials: uint,
    reputation-score: uint
  }
)

;; Skill name to ID mapping for easy lookup
(define-map skill-name-to-id
  (string-ascii 50)
  uint
)

;; Read-only functions

(define-read-only (get-validator (validator principal))
  (map-get? validators validator)
)

(define-read-only (get-skill (skill-id uint))
  (map-get? skills skill-id)
)

(define-read-only (get-credential (credential-id uint))
  (map-get? credentials credential-id)
)

(define-read-only (get-user-reputation (user principal))
  (default-to
    { total-credentials: u0, verified-credentials: u0, reputation-score: u0 }
    (map-get? user-reputation user)
  )
)

(define-read-only (get-attestation (credential-id uint) (validator principal))
  (map-get? attestations { credential-id: credential-id, validator: validator })
)

(define-read-only (is-validator (address principal))
  (match (map-get? validators address)
    validator (get active validator)
    false
  )
)

(define-read-only (get-total-validators)
  (var-get total-validators)
)

(define-read-only (get-credential-nonce)
  (var-get credential-nonce)
)

(define-read-only (get-skill-by-name (skill-name (string-ascii 50)))
  (match (map-get? skill-name-to-id skill-name)
    skill-id (map-get? skills skill-id)
    none
  )
)

(define-read-only (get-reputation-tier (reputation uint))
  (if (>= reputation reputation-threshold-gold)
    "Gold"
    (if (>= reputation reputation-threshold-silver)
      "Silver"
      (if (>= reputation reputation-threshold-bronze)
        "Bronze"
        "None"
      )
    )
  )
)

;; Public functions

;; Register as a validator by staking tokens
(define-public (register-validator (stake-amount uint))
  (let
    (
      (validator tx-sender)
    )
    ;; Check minimum stake
    (asserts! (>= stake-amount min-validator-stake) err-insufficient-stake)

    ;; Check not already a validator
    (asserts! (is-none (map-get? validators validator)) err-already-validator)

    ;; Transfer stake to contract (in production, implement STX transfer)
    ;; Note: In a production contract, you would use stx-transfer? here

    ;; Register validator
    (map-set validators validator {
      stake: stake-amount,
      reputation: u0,
      total-attestations: u0,
      active: true,
      joined-at: stacks-block-height
    })

    ;; Increment total validators
    (var-set total-validators (+ (var-get total-validators) u1))

    (ok true)
  )
)

;; Increase validator stake
(define-public (increase-stake (additional-stake uint))
  (let
    (
      (validator tx-sender)
      (current-validator (unwrap! (map-get? validators validator) err-validator-not-found))
    )
    ;; Update stake
    (map-set validators validator
      (merge current-validator { stake: (+ (get stake current-validator) additional-stake) })
    )

    (ok true)
  )
)

;; Deactivate validator status
(define-public (deactivate-validator)
  (let
    (
      (validator tx-sender)
      (current-validator (unwrap! (map-get? validators validator) err-validator-not-found))
    )
    ;; Set validator as inactive
    (map-set validators validator
      (merge current-validator { active: false })
    )

    ;; Decrement total validators
    (var-set total-validators (- (var-get total-validators) u1))

    ;; In production, return stake to validator

    (ok true)
  )
)

;; Create a new skill category
(define-public (create-skill (skill-name (string-ascii 50)) (description (string-ascii 200)))
  (let
    (
      (skill-id (+ (var-get skill-nonce) u1))
    )
    ;; Check if skill name already exists
    (asserts! (is-none (map-get? skill-name-to-id skill-name)) err-invalid-skill)

    ;; Create skill
    (map-set skills skill-id {
      name: skill-name,
      description: description,
      created-by: tx-sender,
      active: true
    })

    ;; Map name to ID
    (map-set skill-name-to-id skill-name skill-id)

    ;; Increment nonce
    (var-set skill-nonce skill-id)

    (ok skill-id)
  )
)

;; Issue a credential to a user
(define-public (issue-credential (holder principal) (skill-id uint))
  (let
    (
      (credential-id (+ (var-get credential-nonce) u1))
      (skill (unwrap! (map-get? skills skill-id) err-invalid-skill))
    )
    ;; Check that skill is active
    (asserts! (get active skill) err-invalid-skill)

    ;; Create credential
    (map-set credentials credential-id {
      holder: holder,
      skill-id: skill-id,
      issuer: tx-sender,
      attestations: u0,
      issued-at: stacks-block-height,
      verified: false
    })

    ;; Increment credential nonce
    (var-set credential-nonce credential-id)

    ;; Update user reputation
    (match (map-get? user-reputation holder)
      existing-rep (map-set user-reputation holder
        (merge existing-rep {
          total-credentials: (+ (get total-credentials existing-rep) u1)
        })
      )
      ;; Initialize reputation if not exists
      (map-set user-reputation holder {
        total-credentials: u1,
        verified-credentials: u0,
        reputation-score: u0
      })
    )

    (ok credential-id)
  )
)

;; Validators attest to a credential
(define-public (attest-credential (credential-id uint))
  (let
    (
      (validator tx-sender)
      (validator-data (unwrap! (map-get? validators validator) err-not-validator))
      (credential (unwrap! (map-get? credentials credential-id) err-credential-not-found))
      (holder (get holder credential))
    )
    ;; Check validator is active
    (asserts! (get active validator-data) err-not-validator)

    ;; Check not already attested
    (asserts! (is-none (map-get? attestations { credential-id: credential-id, validator: validator }))
      err-already-attested)

    ;; Record attestation
    (map-set attestations
      { credential-id: credential-id, validator: validator }
      { attested: true, timestamp: stacks-block-height }
    )

    ;; Update credential attestation count
    (let
      (
        (new-attestation-count (+ (get attestations credential) u1))
      )
      (map-set credentials credential-id
        (merge credential {
          attestations: new-attestation-count,
          verified: (>= new-attestation-count u3)  ;; Verified after 3 attestations
        })
      )

      ;; Update validator stats and reputation
      (map-set validators validator
        (merge validator-data {
          total-attestations: (+ (get total-attestations validator-data) u1),
          reputation: (+ (get reputation validator-data) u10)  ;; +10 rep per attestation
        })
      )

      ;; Update credential holder reputation if verified
      (if (>= new-attestation-count u3)
        (match (map-get? user-reputation holder)
          existing-rep (map-set user-reputation holder
            (merge existing-rep {
              verified-credentials: (+ (get verified-credentials existing-rep) u1),
              reputation-score: (+ (get reputation-score existing-rep) u50)  ;; +50 rep per verified credential
            })
          )
          false
        )
        true
      )
    )

    (ok true)
  )
)

;; Revoke a credential (only by issuer or contract owner)
(define-public (revoke-credential (credential-id uint))
  (let
    (
      (credential (unwrap! (map-get? credentials credential-id) err-credential-not-found))
    )
    ;; Check authorization
    (asserts! (or (is-eq tx-sender (get issuer credential)) (is-eq tx-sender contract-owner))
      err-not-authorized)

    ;; Mark as unverified
    (map-set credentials credential-id
      (merge credential { verified: false, attestations: u0 })
    )

    (ok true)
  )
)

;; Award bonus reputation to user (contract owner only)
(define-public (award-reputation (user principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)

    (match (map-get? user-reputation user)
      existing-rep (map-set user-reputation user
        (merge existing-rep {
          reputation-score: (+ (get reputation-score existing-rep) amount)
        })
      )
      ;; Initialize if not exists
      (map-set user-reputation user {
        total-credentials: u0,
        verified-credentials: u0,
        reputation-score: amount
      })
    )

    (ok true)
  )
)

;; Initialize contract
(begin
  (print "CredentialProtocol initialized")
)
