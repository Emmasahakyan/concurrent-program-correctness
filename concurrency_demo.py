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
