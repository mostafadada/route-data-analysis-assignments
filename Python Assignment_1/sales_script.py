import math


def get_sales():
    """Ask for daily sales until a negative number is entered."""
    sales = []
    while True:
        text = input(f"Day {len(sales) + 1} sales (negative number to stop): ")
        try:
            amount = float(text)
        except ValueError:
            print("Invalid input. Please enter a number, for example 1500.")
            continue

        # float() also accepts "nan" and "inf", which are not real sales
        if not math.isfinite(amount):
            print("Invalid input. Please enter a number, for example 1500.")
            continue

        if amount < 0:
            break
        sales.append(amount)
    return sales


def make_sales_dict(sales):
    """Return a dictionary: day number -> sale amount."""
    sales_by_day = {}
    for day, amount in enumerate(sales, start=1):
        sales_by_day[day] = amount
    return sales_by_day


def total_sales(sales):
    return sum(sales)


def average_sales(sales):
    return total_sales(sales) / len(sales)


def maximum_sale(sales):
    return max(sales)


def minimum_sale(sales):
    return min(sales)


sales = get_sales()

# With no sales, average / max / min cannot be calculated
if len(sales) == 0:
    print("No sales were entered.")
else:
    sales_by_day = make_sales_dict(sales)

    print("\nSales list:", sales)
    print("Sales by day:", sales_by_day)
    print(f"Total sales:   {total_sales(sales):,.2f}")
    print(f"Average sales: {average_sales(sales):,.2f}")
    print(f"Maximum sale:  {maximum_sale(sales):,.2f}")
    print(f"Minimum sale:  {minimum_sale(sales):,.2f}")
