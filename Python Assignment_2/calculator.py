import math


def add_numbers(a, b):
    return a + b


def subtract_numbers(a, b):
    return a - b


def multiply_numbers(a, b):
    return a * b


def divide_numbers(a, b):
    """Return a / b, or None when b is zero."""
    if b == 0:
        return None
    return a / b


def get_number(message, minimum=-math.inf, maximum=math.inf):
    """Keep asking until the user enters a valid number in the allowed range."""
    while True:
        try:
            number = float(input(message))
        except ValueError:
            print("Invalid input. Please enter a number.")
            continue

        # float() also accepts "nan" and "inf", which are not real amounts
        if not math.isfinite(number):
            print("Invalid input. Please enter a number.")
        elif number < minimum or number > maximum:
            print("This number is out of the allowed range.")
        else:
            return number


def apply_discount(price, discount_rate):
    """Return the price after a discount. discount_rate is a percentage, e.g. 20."""
    final_price = lambda p, rate: p - (p * rate / 100)
    return final_price(price, discount_rate)


# Each menu choice points to its symbol and its function from Task 1
OPERATIONS = {
    "1": ("+", add_numbers),
    "2": ("-", subtract_numbers),
    "3": ("*", multiply_numbers),
    "4": ("/", divide_numbers),
}


def show_menu():
    print("\n===== Calculator =====")
    print("1. Addition")
    print("2. Subtraction")
    print("3. Multiplication")
    print("4. Division")
    print("5. Exit")


def get_choice():
    while True:
        choice = input("Choose from 1 to 5: ").strip()
        if choice in ("1", "2", "3", "4", "5"):
            return choice
        print("Invalid choice. Please choose from 1 to 5.")


def calculate(choice):
    """Ask for two numbers, run the chosen operation and print the result."""
    symbol, operation = OPERATIONS[choice]
    a = get_number("First number: ")
    b = get_number("Second number: ")
    result = operation(a, b)

    if result is None:
        print("Error: cannot divide by zero.")
    else:
        print(f"{a:,} {symbol} {b:,} = {round(result, 4):,}")


def run_calculator():
    while True:
        show_menu()
        choice = get_choice()
        if choice == "5":
            print("Goodbye!")
            break
        calculate(choice)


run_calculator()
