---------------- MODULE SafeBank ----------------
EXTENDS Naturals, Integers

CONSTANTS InitialBalance, Withdrawal, Deposit

ASSUME InitialBalance = 1000
ASSUME Withdrawal = 100
ASSUME Deposit = 200

VARIABLES balance, pcA, pcB
vars == <<balance, pcA, pcB>>

Init ==
    /\ balance = InitialBalance
    /\ pcA = "Ready"
    /\ pcB = "Ready"

\* Each complete read-modify-write operation is atomic.
\* This abstracts the critical section protected by a mutex.
AAtomic ==
    /\ pcA = "Ready"
    /\ balance' = balance - Withdrawal
    /\ pcA' = "Done"
    /\ UNCHANGED pcB

BAtomic ==
    /\ pcB = "Ready"
    /\ balance' = balance + Deposit
    /\ pcB' = "Done"
    /\ UNCHANGED pcA

Next == AAtomic \/ BAtomic
Spec == Init /\ [][Next]_vars

TypeOK ==
    /\ balance \in Nat
    /\ pcA \in {"Ready", "Done"}
    /\ pcB \in {"Ready", "Done"}

FinalBalanceCorrect ==
    (pcA = "Done" /\ pcB = "Done") => balance = 1100

====================================================
