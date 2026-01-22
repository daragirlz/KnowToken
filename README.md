KnowToken Smart Contract

 Overview

KnowToken is a Claritybased smart contract for a gamified learning platform built on the Stacks blockchain. Students earn tokens for answering educational questions correctly, with token rewards scaled by question difficulty. The contract ensures immutable tracking of answers and transparent reward distribution through blockchain technology.

 Features

 Decentralized Question Management: Questions stored onchain with difficulty levels and correct answers
 DifficultyBased Rewards: Token multipliers from 1x to 3x based on question difficulty (levels 15)
 Immutable Answer Records: All student answers permanently recorded on the blockchain
 Token Balance Tracking: Realtime balance updates for each student
 Prevention of Duplicate Answers: Students can only answer each question once
 OwnerControlled Questions: Contract owner can create and manage questions

 Token Reward Structure

 Difficulty  Multiplier  Tokens Earned 

 1 (Easy)  1.0x  10 STX 
 2  1.5x  15 STX 
 3 (Medium)  2.0x  20 STX 
 4  2.5x  25 STX 
 5 (Hard)  3.0x  30 STX 

 Contract Functions

 Public Functions

 createquestion (difficulty uint) (correctanswer stringascii)
Creates a new question in the system.
 Caller: Contract owner only
 Parameters:
   difficulty: Question difficulty (15)
   correctanswer: The correct answer string
 Returns: Question ID on success

 submitanswer (questionid uint) (answer stringascii)
Submit an answer to a question and earn tokens if correct.
 Caller: Any student
 Parameters:
   questionid: ID of the question
   answer: Student's answer
 Returns: Object with iscorrect and tokensearned
 Constraints: Each student can only answer each question once

 ReadOnly Functions

 getbalance (student principal)
Get the token balance for a student.
 Returns: Token balance as uint

 getquestion (questionid uint)
Retrieve question details (difficulty, correct answer, creator, creation block).
 Returns: Question object or none

 getanswer (student principal) (questionid uint)
Get a student's answer to a specific question.
 Returns: Answer object with answer text, correctness, tokens earned, and submission block

 gettotalquestions ()
Get the total number of questions created.
 Returns: Total question count as uint

 Clarity Syntax & Standards

 Follows Clarity naming conventions (kebabcase for functions)
 Typesafe with explicit type declarations
 Uses immutable data structures (maps) for persistent storage
 Implements proper error handling with descriptive error codes
 Compatible with Clarinet v0.35+

 Error Codes

 err u100: Unauthorized (only owner can create questions)
 err u101: Question not found
 err u102: Student already answered this question
 err u103: Invalid difficulty level (must be 15)

 Installation & Testing

 Prerequisites
 Clarinet installed (npm install g @hirosystems/clarinet)
 Node.js 16+

 Setup
bash
clarinet new knowtoken
cd knowtoken
 Copy the contract code into contracts/knowtoken.clar
clarinet check
clarinet test


 Quick Test

shellscript
clarinet console


Then run:

plaintext
(contractcall? .knowtoken createquestion u3 "What is 2+2?")
(contractcall? .knowtoken submitanswer u1 "4")
(contractcall? .knowtoken getbalance txsender)


 Contract State

 Data Maps

 questions: Stores question metadata (difficulty, correct answer, creator, timestamp)
 studentbalances: Tracks total tokens per student principal
 studentanswers: Records all student responses with correctness and reward


 Variables

 nextquestionid: Counter for autoincrementing question IDs


 Security Considerations

 Questions can only be created by contract owner
 Answers are immutable once submitted
 Each student can only earn rewards once per question
 All functions include assertion checks
 Passes clarinet check validation


 Future Enhancements

 Leaderboard system
 Question categories/tags
 Timed questions
 Student reputation scores
 Withdrawable token conversion to STX
 Admin role management


 License

MIT

 Support

For issues or questions, please open an issue in the repository.