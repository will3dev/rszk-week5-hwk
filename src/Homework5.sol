// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Homework5 {
    // Elliptic curve parameters for alt_bn128 (used by Ethereum precompiles)
    uint256 constant CURVE_ORDER = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

    struct ECPoint {
        uint256 x;
        uint256 y;
    }

    uint256 constant G_X = 1;
    uint256 constant G_Y = 2;

    // Problem 1: Rational Numbers
    // Claim: "I know two rational numbers that add up to num/den"
    // Proof: ([A], [B], num, den)
    function rationalAdd(
        ECPoint calldata A,
        ECPoint calldata B,
        uint256 num,
        uint256 den
    ) public view returns (bool verified) {
        // Verify that A + B = (num/den) * G
        // This means: A + B = (num * den^(-1) mod CURVE_ORDER) * G

        // Add the two points together using ecAdd precompile
        ECPoint memory point_sum = pointAddition(A, B);

        // Convert the rational number to a point: (num/den) * G
        uint256 denInverse = modInv(den);
        uint256 rationalConverted = mulmod(num, denInverse, CURVE_ORDER);
        ECPoint memory rational_point = scalarMulGenerator(rationalConverted);

        // Compare to see if they match
        return (rational_point.x == point_sum.x && rational_point.y == point_sum.y);
    }

    // Problem 2: Matrix Multiplication
    // Verify that M * s = o (where o is multiplied by generator G)
    function matmul(
        uint256[] calldata matrix,  // n x n matrix (flattened)
        uint256 n,                   // dimension (n x n matrix, n x 1 vectors)
        ECPoint[] calldata s,        // n elements (vector of points)
        uint256[] calldata o         // n elements (scalars)
    ) public view returns (bool verified) {
        // Validate inputs
        require(matrix.length == n * n, "Invalid matrix dimensions");
        require(s.length == n, "Invalid s vector length");
        require(o.length == n, "Invalid o vector length");
        require(n > 0, "Matrix cannot be empty");

        // iterate over matrix going row by row multiplying each position in a row by s 
            // sum output values of the row then check to see if the values match o * G
        bool pass = true;
        for (uint256 i = 0; i < n; i++) {
            
            // these are the resulting points from completing the point addition on a particular row
            ECPoint memory point_results = scalarMul(matrix[i * n + 0], s[0]);
            for (uint256 j = 1; j < n; j++) {
                ECPoint memory matrixPointMul = scalarMul(matrix[i * n + j], s[j]);
                point_results = pointAddition(point_results, matrixPointMul); 
            }

            // calculate the value of o[i] * G for the row
            ECPoint memory oG = scalarMulGenerator(o[i]);

            // compare the row sum for Ms to see if it matches oG
            if (oG.x != point_results.x || oG.y != point_results.y) {
                return false;
            }
        }

        return pass;
    } 

    // Helper function: Modular exponentiation using precompile at address(5)
    function modExp(
        uint256 base,
        uint256 exp,
        uint256 mod
    ) public view returns (uint256) {
        bytes memory precompileData = abi.encode(32, 32, 32, base, exp, mod);
        (bool ok, bytes memory data) = address(5).staticcall(precompileData);
        require(ok, "modExp failed");
        return abi.decode(data, (uint256));
    }

    // Helper: Compute modular multiplicative inverse using Fermat's little theorem
    // a^(-1) mod p = a^(p-2) mod p (when p is prime)
    function modInv(uint256 a) public view returns (uint256) {
        return modExp(a, CURVE_ORDER - 2, CURVE_ORDER);
    }

    // used to multiply a scalar by the generator point.
    function scalarMulGenerator(uint256 scalar) internal view returns (ECPoint memory) {
        (bool success, bytes memory result) = address(7).staticcall(
            abi.encode(G_X, G_Y, scalar)
        );
        require(success, "ecMul failed");
        (uint256 x, uint256 y) = abi.decode(result, (uint256, uint256));
        return ECPoint(x, y);
    }

    // used to multiply a scalar by a point
    function scalarMul(uint256 scalar, ECPoint memory point) internal view returns (ECPoint memory) {
        (bool success, bytes memory result) = address(7).staticcall(
            abi.encode(point.x, point.y, scalar)
        );
        require(success, "ecMul failed");
        (uint256 x, uint256 y) = abi.decode(result, (uint256, uint256));
        return ECPoint(x, y);
    }

    // Used to add two points together
    function pointAddition(ECPoint memory A, ECPoint memory B) internal view returns(ECPoint memory) {
        (bool success, bytes memory result) = address(6).staticcall(
            abi.encode(A.x, A.y, B.x, B.y)
        );
        require(success, "ecAdd failed");
        (uint256 x, uint256 y) = abi.decode(result, (uint256, uint256));
        return ECPoint(x, y);
    }
}
