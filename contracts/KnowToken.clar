;; KnowToken - Gamified Learning Platform
;; Tracks student tokens earned through correct answers with difficulty-based rewards

(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-question-not-found (err u101))
(define-constant err-already-answered (err u102))
(define-constant err-invalid-difficulty (err u103))

;; Question structure: { difficulty: u1-u5, correct-answer: string, creator: principal }
(define-map questions 
  { question-id: uint } 
  { difficulty: uint, correct-answer: (string-ascii 256), creator: principal, created-at: uint }
)

;; Student balances: principal -> token balance
(define-map student-balances principal uint)

;; Student answers: { student: principal, question-id: uint } -> { answer: string, is-correct: bool, tokens-earned: uint }
(define-map student-answers 
  { student: principal, question-id: uint }
  { answer: (string-ascii 256), is-correct: bool, tokens-earned: uint, answered-at: uint }
)

;; Global question counter
(define-data-var next-question-id uint u1)

;; Difficulty multipliers: 1x, 1.5x, 2x, 2.5x, 3x
(define-read-only (get-multiplier (difficulty uint))
  (if (is-eq difficulty u1)
    u100
    (if (is-eq difficulty u2)
      u150
      (if (is-eq difficulty u3)
        u200
        (if (is-eq difficulty u4)
          u250
          (if (is-eq difficulty u5)
            u300
            u100
          )
        )
      )
    )
  )
)

;; Create a new question (only contract owner)
(define-public (create-question (difficulty uint) (correct-answer (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (and (>= difficulty u1) (<= difficulty u5)) err-invalid-difficulty)
    (let ((question-id (var-get next-question-id)))
      (map-set questions 
        { question-id: question-id }
        { difficulty: difficulty, correct-answer: correct-answer, creator: contract-owner, created-at: block-height }
      )
      (var-set next-question-id (+ question-id u1))
      (ok question-id)
    )
  )
)

;; Submit answer and earn tokens
(define-public (submit-answer (question-id uint) (answer (string-ascii 256)))
  (let (
    (question (map-get? questions { question-id: question-id }))
    (previous-answer (map-get? student-answers { student: tx-sender, question-id: question-id }))
  )
    (asserts! (is-some question) err-question-not-found)
    (asserts! (is-none previous-answer) err-already-answered)
    (let (
      (q (unwrap-panic question))
      (is-correct (is-eq answer (get correct-answer q)))
      (base-reward u10)
      (multiplier (get-multiplier (get difficulty q)))
      (tokens-earned (if is-correct (/ (* base-reward multiplier) u100) u0))
    )
      (map-set student-answers
        { student: tx-sender, question-id: question-id }
        { answer: answer, is-correct: is-correct, tokens-earned: tokens-earned, answered-at: block-height }
      )
      (if is-correct
        (map-set student-balances tx-sender (+ (get-balance tx-sender) tokens-earned))
        true
      )
      (ok { is-correct: is-correct, tokens-earned: tokens-earned })
    )
  )
)

;; Get student token balance
(define-read-only (get-balance (student principal))
  (default-to u0 (map-get? student-balances student))
)

;; Get question details
(define-read-only (get-question (question-id uint))
  (map-get? questions { question-id: question-id })
)

;; Get student answer (without revealing correct answer)
(define-read-only (get-answer (student principal) (question-id uint))
  (map-get? student-answers { student: student, question-id: question-id })
)

;; Get total questions created
(define-read-only (get-total-questions)
  (- (var-get next-question-id) u1)
)