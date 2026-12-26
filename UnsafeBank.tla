---------------- MODULE UnsafeBank ----------------
EXTENDS Naturals, Integers

CONSTANTS InitialBalance, Withdrawal, Deposit

ASSUME InitialBalance = 1000
ASSUME Withdrawal = 100
ASSUME Deposit = 200

VARIABLES balance, localA, localB, pcA, pcB
vars == <<balance, localA, localB, pcA, pcB>>

Init ==
    /\ balance = InitialBalance
    /\ localA = 0
    /\ localB = 0
    /\ pcA = "Read"
    /\ pcB = "Read"

ARead ==
    /\ pcA = "Read"
    /\ localA' = balance
    /\ pcA' = "Calculate"
    /\ UNCHANGED <<balance, localB, pcB>>

ACalculate ==
    /\ pcA = "Calculate"
    /\ localA' = localA - Withdrawal
    /\ pcA' = "Write"
    /\ UNCHANGED <<balance, localB, pcB>>

AWrite ==
    /\ pcA = "Write"
    /\ balance' = localA
    /\ pcA' = "Done"
    /\ UNCHANGED <<localA, localB, pcB>>

BRead ==
    /\ pcB = "Read"
    /\ localB' = balance
    /\ pcB' = "Calculate"
    /\ UNCHANGED <<balance, localA, pcA>>

BCalculate ==
    /\ pcB = "Calculate"
    /\ localB' = localB + Deposit
    /\ pcB' = "Write"
    /\ UNCHANGED <<balance, localA, pcA>>

BWrite ==
    /\ pcB = "Write"
    /\ balance' = localB
    /\ pcB' = "Done"
    /\ UNCHANGED <<localA, localB, pcA>>

Next ==
    \/ ARead \/ ACalculate \/ AWrite
    \/ BRead \/ BCalculate \/ BWrite

Spec == Init /\ [][Next]_vars

TypeOK ==
    /\ balance \in Nat
    /\ localA \in Int
    /\ localB \in Int
    /\ pcA \in {"Read", "Calculate", "Write", "Done"}
    /\ pcB \in {"Read", "Calculate", "Write", "Done"}

FinalBalanceCorrect ==
    (pcA = "Done" /\ pcB = "Done") => balance = 1100

====================================================
