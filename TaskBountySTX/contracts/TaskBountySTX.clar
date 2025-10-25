;; TaskBounty STX - Freelance Task Management Platform
;; Manage bounties and task completion tracking on Stacks blockchain

;; Error codes
(define-constant ERR-UNAUTHORIZED-ACTION (err u200))
(define-constant ERR-BOUNTY-POOL-MISSING (err u201))
(define-constant ERR-REWARD-TOO-LOW (err u202))
(define-constant ERR-NOT-CONTRIBUTOR (err u203))

;; Data variables
(define-data-var bounty-pool-counter uint u0)

;; Data maps
(define-map bounty-pools
  { pool-id: uint }
  {
    title: (string-ascii 50),
    initiator: principal,
    open: bool
  }
)

(define-map contributors
  { pool-id: uint, worker: principal }
  { participating: bool }
)

(define-map rewards
  { pool-id: uint, worker: principal }
  { earnings: int }
)

;; Initialize new bounty pool
(define-public (launch-bounty-pool (title (string-ascii 50)))
  (let
    (
      (pool-id (+ (var-get bounty-pool-counter) u1))
    )
    (map-set bounty-pools
      { pool-id: pool-id }
      {
        title: title,
        initiator: tx-sender,
        open: true
      }
    )
    (map-set contributors
      { pool-id: pool-id, worker: tx-sender }
      { participating: true }
    )
    (map-set rewards
      { pool-id: pool-id, worker: tx-sender }
      { earnings: 0 }
    )
    (var-set bounty-pool-counter pool-id)
    (ok pool-id)
  )
)

;; Add contributor to bounty pool
(define-public (onboard-contributor (pool-id uint) (worker principal))
  (let
    (
      (pool (unwrap! (map-get? bounty-pools { pool-id: pool-id }) ERR-BOUNTY-POOL-MISSING))
    )
    (asserts! (is-eq tx-sender (get initiator pool)) ERR-UNAUTHORIZED-ACTION)
    
    (map-set contributors
      { pool-id: pool-id, worker: worker }
      { participating: true }
    )
    (map-set rewards
      { pool-id: pool-id, worker: worker }
      { earnings: 0 }
    )
    (ok true)
  )
)

;; Distribute reward for completed task
(define-public (distribute-reward (pool-id uint) (reward-amount uint) (recipient principal))
  (let
    (
      (distributor tx-sender)
      (split (/ reward-amount u2))
      (pool (unwrap! (map-get? bounty-pools { pool-id: pool-id }) ERR-BOUNTY-POOL-MISSING))
      (distributor-earnings (default-to 0 (get earnings (map-get? rewards { pool-id: pool-id, worker: distributor }))))
      (recipient-earnings (default-to 0 (get earnings (map-get? rewards { pool-id: pool-id, worker: recipient }))))
    )
    (asserts! (> reward-amount u0) ERR-REWARD-TOO-LOW)
    (asserts! (is-some (map-get? contributors { pool-id: pool-id, worker: distributor })) ERR-NOT-CONTRIBUTOR)
    (asserts! (is-some (map-get? contributors { pool-id: pool-id, worker: recipient })) ERR-NOT-CONTRIBUTOR)
    
    (map-set rewards
      { pool-id: pool-id, worker: distributor }
      { earnings: (+ distributor-earnings (- (to-int reward-amount) (to-int split))) }
    )
    (map-set rewards
      { pool-id: pool-id, worker: recipient }
      { earnings: (- recipient-earnings (to-int split)) }
    )
    
    (ok true)
  )
)

;; Read-only functions
(define-read-only (fetch-pool (pool-id uint))
  (map-get? bounty-pools { pool-id: pool-id })
)

(define-read-only (fetch-earnings (pool-id uint) (worker principal))
  (default-to 0 
    (get earnings (map-get? rewards { pool-id: pool-id, worker: worker }))
  )
)

(define-read-only (fetch-pool-counter)
  (var-get bounty-pool-counter)
)