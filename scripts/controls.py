"""Independent finite oracle for the admission boundary (not a historical grade)."""
from itertools import product

STATUSES = ("attested", "unreviewed", "contested", "rejected")
ROWS = tuple(product(STATUSES, (False, True)))  # status, source shape

def admitted(certified, rows):
    if not certified or not rows:
        return False
    return all(s == "attested" and shape for s, shape in rows)

def main():
    checked = 0
    positive = 0
    # Independent expected count: for every nonempty length there is exactly
    # one eligible row sequence, and only certified coverage admits it.
    for n in range(5):
        n_positive = 0
        for rows in product(ROWS, repeat=n):
            for coverage in (False, True):
                result = admitted(coverage, rows)
                expected = coverage and bool(n) and rows == (("attested", True),) * n
                assert result == expected
                n_positive += result
                checked += 1
        assert n_positive == int(n > 0)
        positive += n_positive
    print(f"{checked} boundary states; {positive} admitted; no grade computed")

if __name__ == "__main__":
    main()
