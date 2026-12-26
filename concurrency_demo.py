import threading

INITIAL_BALANCE = 1000
WITHDRAWAL = 100
DEPOSIT = 200


class BankAccount:
    def __init__(self, balance):
        self.balance = balance


def unsafe_demo():
    print("\n=== UNSAFE: LOST UPDATE ===")
    account = BankAccount(INITIAL_BALANCE)

    a_read = threading.Event()
    b_read = threading.Event()
    a_written = threading.Event()

    def withdraw():
        old = account.balance
        print(f"A1: reads {old}")
        a_read.set()
        b_read.wait()

        new = old - WITHDRAWAL
        print(f"A2: calculates {old} - {WITHDRAWAL} = {new}")
        account.balance = new
        print(f"A3: writes {new}")
        a_written.set()

    def deposit():
        a_read.wait()
        old = account.balance
        print(f"B1: reads {old}")
        b_read.set()

        new = old + DEPOSIT
        print(f"B2: calculates {old} + {DEPOSIT} = {new}")
        a_written.wait()

        account.balance = new
        print(f"B3: writes {new}")

    thread_a = threading.Thread(target=withdraw)
    thread_b = threading.Thread(target=deposit)

    thread_a.start()
    thread_b.start()

    thread_a.join()
    thread_b.join()

    print(f"Expected: 1100; actual: {account.balance}")


def safe_demo():
    print("\n=== SAFE: MUTUAL EXCLUSION WITH threading.Lock ===")
    account = BankAccount(INITIAL_BALANCE)
    lock = threading.Lock()

    def withdraw():
        with lock:
            old = account.balance
            print(f"A: enters critical section; reads {old}")
            account.balance = old - WITHDRAWAL
            print(f"A: writes {account.balance}; leaves critical section")

    def deposit():
        with lock:
            old = account.balance
            print(f"B: enters critical section; reads {old}")
            account.balance = old + DEPOSIT
            print(f"B: writes {account.balance}; leaves critical section")

    thread_a = threading.Thread(target=withdraw)
    thread_b = threading.Thread(target=deposit)

    thread_a.start()
    thread_b.start()

    thread_a.join()
    thread_b.join()

    print(f"Expected: 1100; actual: {account.balance}")


if __name__ == "__main__":
    unsafe_demo()
    safe_demo()
