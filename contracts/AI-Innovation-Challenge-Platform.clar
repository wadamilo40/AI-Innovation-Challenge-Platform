(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-CHALLENGE-NOT-FOUND (err u404))
(define-constant ERR-SOLUTION-NOT-FOUND (err u405))
(define-constant ERR-INSUFFICIENT-FUNDS (err u402))
(define-constant ERR-CHALLENGE-CLOSED (err u403))
(define-constant ERR-ALREADY-SUBMITTED (err u406))
(define-constant ERR-DEADLINE-PASSED (err u407))
(define-constant ERR-INVALID-STATUS (err u408))
(define-constant ERR-NOT-JUDGE (err u409))

(define-constant CONTRACT-OWNER tx-sender)

(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-JUDGING u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-CANCELLED u4)

(define-constant SOLUTION-SUBMITTED u1)
(define-constant SOLUTION-WINNER u2)
(define-constant SOLUTION-REJECTED u3)

(define-data-var challenge-nonce uint u0)
(define-data-var solution-nonce uint u0)
(define-data-var platform-fee uint u5)
(define-data-var min-prize uint u1000)

(define-map challenges
  { challenge-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    prize-pool: uint,
    deadline: uint,
    created-at: uint,
    status: uint,
    judge: (optional principal),
    winner-solution: (optional uint),
    total-solutions: uint,
    ai-assisted: bool
  }
)

(define-map solutions
  { solution-id: uint }
  {
    challenge-id: uint,
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 1000),
    github-link: (string-ascii 200),
    demo-link: (string-ascii 200),
    submitted-at: uint,
    status: uint,
    votes: uint,
    ai-score: (optional uint)
  }
)

(define-map challenge-judges
  { challenge-id: uint, judge: principal }
  {
    assigned-at: uint,
    active: bool
  }
)

(define-map solution-votes
  { solution-id: uint, voter: principal }
  {
    voted-at: uint,
    vote-weight: uint
  }
)

(define-map participant-profiles
  { participant: principal }
  {
    solutions-submitted: uint,
    challenges-won: uint,
    total-earned: uint,
    reputation-score: uint,
    ai-expertise: bool
  }
)

(define-public (create-challenge
  (title (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))
  (prize-pool uint)
  (duration-blocks uint)
  (ai-assisted bool)
)
  (let
    (
      (challenge-id (+ (var-get challenge-nonce) u1))
      (creator tx-sender)
      (deadline (+ stacks-block-height duration-blocks))
    )
    (asserts! (>= prize-pool (var-get min-prize)) ERR-INSUFFICIENT-FUNDS)
    (asserts! (> duration-blocks u0) ERR-INVALID-INPUT)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    
    (try! (stx-transfer? prize-pool creator (as-contract tx-sender)))
    
    (map-set challenges
      {challenge-id: challenge-id}
      {
        creator: creator,
        title: title,
        description: description,
        category: category,
        prize-pool: prize-pool,
        deadline: deadline,
        created-at: stacks-block-height,
        status: STATUS-ACTIVE,
        judge: none,
        winner-solution: none,
        total-solutions: u0,
        ai-assisted: ai-assisted
      }
    )
    
    (var-set challenge-nonce challenge-id)
    (ok challenge-id)
  )
)

(define-public (submit-solution
  (challenge-id uint)
  (title (string-ascii 100))
  (description (string-ascii 1000))
  (github-link (string-ascii 200))
  (demo-link (string-ascii 200))
)
  (let
    (
      (solution-id (+ (var-get solution-nonce) u1))
      (creator tx-sender)
      (challenge (unwrap! (map-get? challenges {challenge-id: challenge-id}) ERR-CHALLENGE-NOT-FOUND))
    )
    (asserts! (is-eq (get status challenge) STATUS-ACTIVE) ERR-CHALLENGE-CLOSED)
    (asserts! (< stacks-block-height (get deadline challenge)) ERR-DEADLINE-PASSED)
    (asserts! (> (len title) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u10) ERR-INVALID-INPUT)
    
    (map-set solutions
      {solution-id: solution-id}
      {
        challenge-id: challenge-id,
        creator: creator,
        title: title,
        description: description,
        github-link: github-link,
        demo-link: demo-link,
        submitted-at: stacks-block-height,
        status: SOLUTION-SUBMITTED,
        votes: u0,
        ai-score: none
      }
    )
    
    (map-set challenges
      {challenge-id: challenge-id}
      (merge challenge {total-solutions: (+ (get total-solutions challenge) u1)})
    )
    
    (let
      (
        (profile (default-to
          {solutions-submitted: u0, challenges-won: u0, total-earned: u0, reputation-score: u100, ai-expertise: false}
          (map-get? participant-profiles {participant: creator})
        ))
      )
      (map-set participant-profiles
        {participant: creator}
        (merge profile {solutions-submitted: (+ (get solutions-submitted profile) u1)})
      )
    )
    
    (var-set solution-nonce solution-id)
    (ok solution-id)
  )
)

(define-public (assign-judge (challenge-id uint) (judge principal))
  (let
    (
      (challenge (unwrap! (map-get? challenges {challenge-id: challenge-id}) ERR-CHALLENGE-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get creator challenge)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status challenge) STATUS-ACTIVE) ERR-INVALID-STATUS)
    (asserts! (is-none (get judge challenge)) ERR-ALREADY-SUBMITTED)
    
    (map-set challenges
      {challenge-id: challenge-id}
      (merge challenge {judge: (some judge)})
    )
    
    (map-set challenge-judges
      {challenge-id: challenge-id, judge: judge}
      {
        assigned-at: stacks-block-height,
        active: true
      }
    )
    
    (ok true)
  )
)

(define-public (vote-solution (solution-id uint) (weight uint))
  (let
    (
      (voter tx-sender)
      (solution (unwrap! (map-get? solutions {solution-id: solution-id}) ERR-SOLUTION-NOT-FOUND))
      (challenge (unwrap! (map-get? challenges {challenge-id: (get challenge-id solution)}) ERR-CHALLENGE-NOT-FOUND))
    )
    (asserts! (is-eq (get status challenge) STATUS-ACTIVE) ERR-CHALLENGE-CLOSED)
    (asserts! (< stacks-block-height (get deadline challenge)) ERR-DEADLINE-PASSED)
    (asserts! (and (>= weight u1) (<= weight u10)) ERR-INVALID-INPUT)
    (asserts! (is-none (map-get? solution-votes {solution-id: solution-id, voter: voter})) ERR-ALREADY-SUBMITTED)
    
    (map-set solution-votes
      {solution-id: solution-id, voter: voter}
      {
        voted-at: stacks-block-height,
        vote-weight: weight
      }
    )
    
    (map-set solutions
      {solution-id: solution-id}
      (merge solution {votes: (+ (get votes solution) weight)})
    )
    
    (ok true)
  )
)

(define-public (judge-solution (solution-id uint) (ai-score uint) (is-winner bool))
  (let
    (
      (solution (unwrap! (map-get? solutions {solution-id: solution-id}) ERR-SOLUTION-NOT-FOUND))
      (challenge (unwrap! (map-get? challenges {challenge-id: (get challenge-id solution)}) ERR-CHALLENGE-NOT-FOUND))
      (judge-info (map-get? challenge-judges {challenge-id: (get challenge-id solution), judge: tx-sender}))
    )
    (asserts! (is-some judge-info) ERR-NOT-JUDGE)
    (asserts! (get active (unwrap! judge-info ERR-NOT-JUDGE)) ERR-NOT-AUTHORIZED)
    (asserts! (>= stacks-block-height (get deadline challenge)) ERR-INVALID-STATUS)
    (asserts! (<= ai-score u100) ERR-INVALID-INPUT)
    
    (map-set solutions
      {solution-id: solution-id}
      (merge solution {
        ai-score: (some ai-score),
        status: (if is-winner SOLUTION-WINNER SOLUTION-SUBMITTED)
      })
    )
    
    (begin
      (if is-winner
        (begin
          (map-set challenges
            {challenge-id: (get challenge-id solution)}
            (merge challenge {
              winner-solution: (some solution-id),
              status: STATUS-COMPLETED
            })
          )
          (try! (distribute-prize (get challenge-id solution) solution-id))
        )
        false
      )
      (ok true)
    )
  )
)

(define-public (close-challenge (challenge-id uint))
  (let
    (
      (challenge (unwrap! (map-get? challenges {challenge-id: challenge-id}) ERR-CHALLENGE-NOT-FOUND))
    )
    (asserts! (or 
      (is-eq tx-sender (get creator challenge))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)
    (asserts! (>= stacks-block-height (get deadline challenge)) ERR-INVALID-STATUS)
    
    (map-set challenges
      {challenge-id: challenge-id}
      (merge challenge {status: STATUS-JUDGING})
    )
    
    (ok true)
  )
)

(define-private (distribute-prize (challenge-id uint) (winner-solution-id uint))
  (let
    (
      (challenge (unwrap! (map-get? challenges {challenge-id: challenge-id}) ERR-CHALLENGE-NOT-FOUND))
      (solution (unwrap! (map-get? solutions {solution-id: winner-solution-id}) ERR-SOLUTION-NOT-FOUND))
      (prize-pool (get prize-pool challenge))
      (platform-fee-amount (/ (* prize-pool (var-get platform-fee)) u100))
      (winner-prize (- prize-pool platform-fee-amount))
      (winner (get creator solution))
    )
    
    (try! (as-contract (stx-transfer? winner-prize tx-sender winner)))
    
    (let
      (
        (profile (default-to
          {solutions-submitted: u0, challenges-won: u0, total-earned: u0, reputation-score: u100, ai-expertise: false}
          (map-get? participant-profiles {participant: winner})
        ))
      )
      (map-set participant-profiles
        {participant: winner}
        (merge profile {
          challenges-won: (+ (get challenges-won profile) u1),
          total-earned: (+ (get total-earned profile) winner-prize),
          reputation-score: (+ (get reputation-score profile) u50)
        })
      )
    )
    
    (ok true)
  )
)

(define-public (update-ai-expertise (participant principal) (has-expertise bool))
  (let
    (
      (profile (default-to
        {solutions-submitted: u0, challenges-won: u0, total-earned: u0, reputation-score: u100, ai-expertise: false}
        (map-get? participant-profiles {participant: participant})
      ))
    )
    (asserts! (is-eq tx-sender participant) ERR-NOT-AUTHORIZED)
    
    (map-set participant-profiles
      {participant: participant}
      (merge profile {ai-expertise: has-expertise})
    )
    
    (ok true)
  )
)

(define-read-only (get-challenge (challenge-id uint))
  (map-get? challenges {challenge-id: challenge-id})
)

(define-read-only (get-solution (solution-id uint))
  (map-get? solutions {solution-id: solution-id})
)

(define-read-only (get-participant-profile (participant principal))
  (map-get? participant-profiles {participant: participant})
)

(define-read-only (get-solution-vote (solution-id uint) (voter principal))
  (map-get? solution-votes {solution-id: solution-id, voter: voter})
)

(define-read-only (get-judge-info (challenge-id uint) (judge principal))
  (map-get? challenge-judges {challenge-id: challenge-id, judge: judge})
)

(define-read-only (get-platform-stats)
  {
    total-challenges: (var-get challenge-nonce),
    total-solutions: (var-get solution-nonce),
    platform-fee: (var-get platform-fee),
    min-prize: (var-get min-prize)
  }
)

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-fee u20) ERR-INVALID-INPUT)
    (var-set platform-fee new-fee)
    (ok true)
  )
)

(define-public (set-min-prize (new-min uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-min u0) ERR-INVALID-INPUT)
    (var-set min-prize new-min)
    (ok true)
  )
)

(begin
  (var-set platform-fee u5)
  (var-set min-prize u1000)
)