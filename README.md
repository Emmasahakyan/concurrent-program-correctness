
# Concurrent Program Correctness

[![Python Experiment](https://github.com/Emmasahakyan/concurrent-program-correctness/actions/workflows/python-test.yml/badge.svg)](https://github.com/Emmasahakyan/concurrent-program-correctness/actions/workflows/python-test.yml)
[![TLA+ Model Verification](https://github.com/Emmasahakyan/concurrent-program-correctness/actions/workflows/tla-verification.yml/badge.svg)](https://github.com/Emmasahakyan/concurrent-program-correctness/actions/workflows/tla-verification.yml)

A practical and formal study of concurrent program correctness, demonstrating race conditions, lost updates, mutex-based synchronization, and formal verification using TLA+.

## Overview

This project investigates how concurrent access to shared data can lead to incorrect program behavior and how synchronization mechanisms can prevent such errors.

A simplified bank account scenario is used to demonstrate the problem. Two threads operate on a shared account:

- Thread A withdraws 100 units.
- Thread B deposits 200 units.
- The initial account balance is 1000 units.

The expected final balance is:

\[
1000 - 100 + 200 = 1100
\]

However, without synchronization, an incorrect execution order can cause one update to overwrite the other.

The project combines a Python implementation with formal modeling and verification in TLA+.

## 1. Concurrent Execution and the Lost Update Problem

In the unsafe implementation, both threads can read the same initial balance before either update is fully reflected in the shared account.

A possible execution sequence is:

| Step | Thread A (Withdrawal) | Thread B (Deposit) |
|---|---|---|
| 1 | Reads 1000 | |
| 2 | | Reads 1000 |
| 3 | Calculates 900 | |
| 4 | | Calculates 1200 |
| 5 | Writes 900 | |
| 6 | | Writes 1200 |

The final balance becomes 1200 instead of 1100.

This is an example of a **race condition**, specifically a lost update. The result is incorrect because the second write overwrites the effect of the first operation.

## 2. Mutex-Based Synchronization

The problem is resolved by introducing mutual exclusion.

The Python implementation uses `threading.Lock`, which provides mutex-based synchronization.

The complete read-modify-write operation is protected as a critical section:

1. A thread acquires the lock.
2. It reads the current account balance.
3. It calculates and writes the updated balance.
4. It releases the lock.
5. The other thread can then enter the critical section.

This ensures that only one thread at a time can execute the protected operation.

The lock protects the entire read-modify-write sequence, rather than only the final assignment.

As a result, both updates are preserved and the final balance is 1100.

## 3. Python Implementation

The file `concurrency_demo.py` contains two implementations:

- **Unsafe implementation:** Demonstrates the lost update problem using two threads and controlled synchronization with `threading.Event`.
- **Safe implementation:** Uses `threading.Lock` to protect the shared account balance.

The events coordinate the execution order in the unsafe example, making the race condition reproducible rather than relying on unpredictable thread scheduling.

The safe implementation demonstrates how mutual exclusion prevents the lost update.

### Running the Python experiment

Python 3.12 or later is recommended.

No third-party packages are required.

Run:

```bash
python concurrency_demo.py
```

## 4. Formal Modeling with TLA+

The project includes two TLA+ models that describe the same bank account scenario.

### Unsafe model — `UnsafeBank.tla`

The unsafe model represents each thread's operation as three separate transitions:

- `Read`: Reads the shared balance into a local variable.
- `Calculate`: Computes the updated balance.
- `Write`: Writes the calculated value to the shared variable.

Separating these operations allows TLC to explore different interleavings between the two threads.

Some interleavings result in a lost update and violate the specified correctness invariant.

### Safe model — `SafeBank.tla`

The safe model represents each complete read-modify-write operation as a single atomic transition.

This is an abstraction of the critical section protected by a mutex.

The model does not implement the internal lock mechanism itself. Instead, it represents the mutual exclusion property that the mutex provides.

By treating each complete operation as atomic, the model prevents the two operations from interfering with one another.

## 5. Invariants and Model Checking

Both models define two invariants:

- `TypeOK`: Checks that the variables remain within their specified types and domains.
- `FinalBalanceCorrect`: Checks that when both threads have completed, the final account balance is 1100.

The main correctness condition is:

\[
(pcA = \text{"Done"} \land pcB = \text{"Done"})
\Rightarrow balance = 1100
\]

The models are checked using TLC, the TLA+ model checker.

Expected verification behavior:

| Model | Expected result |
|---|---|
| `UnsafeBank.tla` | TLC finds a counterexample violating `FinalBalanceCorrect`. |
| `SafeBank.tla` | TLC completes without finding an invariant violation. |

The counterexample produced by the unsafe model demonstrates a possible sequence of transitions leading to an incorrect final balance.

The safe model satisfies the specified invariant across its reachable states.

## 6. Project Structure

```text
concurrent-program-correctness/
│
├── concurrency_demo.py
│
├── UnsafeBank.tla
├── UnsafeBank.cfg
│
├── SafeBank.tla
├── SafeBank.cfg
│
└── .github/
    └── workflows/
        ├── python-test.yml
        └── tla-verification.yml
```

| File | Description |
|---|---|
| `concurrency_demo.py` | Python demonstration of the race condition and mutex solution. |
| `UnsafeBank.tla` | TLA+ model of concurrent, unprotected updates. |
| `UnsafeBank.cfg` | TLC configuration for the unsafe model. |
| `SafeBank.tla` | TLA+ model with atomic critical-section operations. |
| `SafeBank.cfg` | TLC configuration for the safe model. |
| `python-test.yml` | GitHub Actions workflow for automated Python testing. |
| `tla-verification.yml` | GitHub Actions workflow for automated TLA+ model checking. |

## 7. Automated Testing with GitHub Actions

Both implementations are integrated with GitHub Actions.

The workflows are triggered automatically on pushes and pull requests. They can also be started manually.

### Python Experiment

The Python workflow:

1. Sets up the Python environment.
2. Executes `concurrency_demo.py`.
3. Checks that the unsafe implementation produces the expected incorrect balance.
4. Checks that the safe implementation produces the correct balance.

### TLA+ Model Verification

The TLA+ workflow:

1. Sets up Java.
2. Downloads the TLA+ command-line tools.
3. Runs TLC against the unsafe model.
4. Checks that the expected invariant violation is detected.
5. Runs TLC against the safe model.
6. Checks that the safe model completes without an invariant violation.

An invariant violation in the unsafe model is an expected result, not a workflow failure. The workflow succeeds when TLC detects the specific expected violation.

## 8. Experimental Results

The Python experiment produces the following results:

| Implementation | Expected Balance | Actual Balance |
|---|---:|---:|
| Without mutex | 1100 | 1200 |
| With mutex | 1100 | 1100 |

The formal verification results complement the Python experiment:

- The unsafe TLA+ model produces a counterexample.
- The safe TLA+ model preserves the specified correctness invariant.

Together, the experiments demonstrate the importance of synchronization when multiple threads access shared mutable data.

## 9. Tools and Technologies

- **Python 3.12** — concurrent programming experiment.
- **Python threading** — thread creation and synchronization.
- **threading.Event** — controlled execution ordering.
- **threading.Lock** — mutex-based mutual exclusion.
- **TLA+** — formal specification of system behavior.
- **TLC** — model checking and invariant verification.
- **Java 21** — runtime for the TLA+ tools.
- **GitHub Actions** — automated execution and verification.

## Scope and Limitations

This project focuses on a simplified shared-state concurrency problem.

The Python experiment demonstrates a controlled lost update and its prevention using a mutex. The TLA+ safe model abstracts the mutex-protected critical section as an atomic operation; it does not formally model the internal implementation of the lock.

The verification establishes the specified properties for these models and their configured state spaces. It is not a proof of every possible property of a general concurrent banking system.

