#!/usr/bin/env python3
"""
Helper script to generate test cases for Homework 5.
Uses py_ecc library for elliptic curve operations on alt_bn128.
"""

from py_ecc.bn128 import G1, multiply, add, eq, curve_order

def point_to_solidity(point):
    """Convert a point to Solidity format."""
    if point is None:
        return "ECPoint(0, 0)"
    return f"ECPoint({point[0]}, {point[1]})"

def generate_rational_add_test():
    """
    Generate test case for Problem 1: Rational Addition
    Claim: "I know two rational numbers that add up to num/den"
    """
    # Choose two secret rational numbers: a/b and c/d
    a, b = 3, 7
    c, d = 5, 11

    # Compute their sum: (a*d + c*b) / (b*d)
    num = (a * d + c * b) % curve_order
    den = (b * d) % curve_order

    # Compute the elliptic curve points
    # A = (a/b) * G = (a * b^(-1) mod curve_order) * G
    scalar_A = (a * pow(b, -1, curve_order)) % curve_order
    scalar_B = (c * pow(d, -1, curve_order)) % curve_order

    A = multiply(G1, scalar_A)
    B = multiply(G1, scalar_B)

    print("=" * 60)
    print("Problem 1: Rational Addition Test Case")
    print("=" * 60)
    print(f"\n// Secret values (not in proof):")
    print(f"// First rational: {a}/{b}")
    print(f"// Second rational: {c}/{d}")
    print(f"// Sum: ({a}*{d} + {c}*{b})/({b}*{d}) = {num}/{den}")
    print(f"\n// Proof components:")
    print(f"Homework5.ECPoint memory A = {point_to_solidity(A)};")
    print(f"Homework5.ECPoint memory B = {point_to_solidity(B)};")
    print(f"uint256 num = {num};")
    print(f"uint256 den = {den};")
    print(f"\nbool result = homework.rationalAdd(A, B, num, den);")
    print(f"assertTrue(result);")

    # Verify the math
    expected = multiply(G1, (num * pow(den, -1, curve_order)) % curve_order)
    actual = add(A, B)
    print(f"\n// Verification (Python): {eq(expected, actual)}")

def generate_matrix_mult_test():
    """
    Generate test case for Problem 2: Matrix Multiplication
    """
    # Define a 3x3 matrix
    matrix = [
        [1, 2, 3],
        [4, 5, 6],
        [7, 8, 9]
    ]
    n = 3

    # Choose secret scalars for s
    s_scalars = [2, 3, 5]

    # Compute s as EC points
    s = [multiply(G1, scalar) for scalar in s_scalars]

    # Compute o = M * s (in scalar space)
    o = []
    for i in range(n):
        row_sum = 0
        for j in range(n):
            row_sum += matrix[i][j] * s_scalars[j]
        o.append(row_sum % curve_order)

    print("\n" + "=" * 60)
    print("Problem 2: Matrix Multiplication Test Case")
    print("=" * 60)
    print(f"\n// Matrix (3x3):")
    for row in matrix:
        print(f"// {row}")
    print(f"\n// Secret scalars (not in proof): {s_scalars}")
    print(f"\n// Flattened matrix for Solidity:")
    flat_matrix = [elem for row in matrix for elem in row]
    print(f"uint256[] memory matrix = new uint256[]({len(flat_matrix)});")
    for idx, val in enumerate(flat_matrix):
        print(f"matrix[{idx}] = {val};")

    print(f"\n// s vector (EC points):")
    print(f"Homework5.ECPoint[] memory s = new Homework5.ECPoint[]({n});")
    for idx, point in enumerate(s):
        print(f"s[{idx}] = {point_to_solidity(point)};")

    print(f"\n// o vector (scalars):")
    print(f"uint256[] memory o = new uint256[]({n});")
    for idx, val in enumerate(o):
        print(f"o[{idx}] = {val};")

    print(f"\nbool result = homework.matmul(matrix, {n}, s, o);")
    print(f"assertTrue(result);")

    # Verify the computation
    print(f"\n// Expected o values: {o}")
    print(f"// Verification: Ms should equal [o[i]*G] for each i")

if __name__ == "__main__":
    print("Installing py_ecc if not already installed...")
    print("Run: pip install py_ecc\n")

    try:
        generate_rational_add_test()
        generate_matrix_mult_test()
    except ImportError:
        print("\nError: py_ecc library not found.")
        print("Please install it with: pip install py_ecc")
