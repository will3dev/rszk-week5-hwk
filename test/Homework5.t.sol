// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../src/Homework5.sol";

contract Homework5Test is Test {
    Homework5 public homework;

    function setUp() public {
        homework = new Homework5();
    }

    // ============================================================
    // Problem 1: Rational Addition Tests
    // ============================================================

    function testRationalAddValidProof() public view {
        // Test case: 3/7 + 5/11 = 68/77
        // Generated using py_ecc with alt_bn128 curve
        Homework5.ECPoint memory A = Homework5.ECPoint(
            10810550548120958814474207833137730106981184736848398922753843308319157298796,
            10227686991017843851764675015499447921395797147867364462481033211091419844846
        );

        Homework5.ECPoint memory B = Homework5.ECPoint(
            21426359173185746910453785755859857983710797857282424594269120996167391811494,
            16613192070063761288309728170854288326687115836661424178284218714126906747158
        );

        uint256 num = 68;
        uint256 den = 77;

        bool result = homework.rationalAdd(A, B, num, den);
        assertTrue(result, "Valid proof should return true");
    }

    function testRationalAddInvalidProof() public view {
        // Use the same points but wrong num/den
        Homework5.ECPoint memory A = Homework5.ECPoint(
            10810550548120958814474207833137730106981184736848398922753843308319157298796,
            10227686991017843851764675015499447921395797147867364462481033211091419844846
        );

        Homework5.ECPoint memory B = Homework5.ECPoint(
            21426359173185746910453785755859857983710797857282424594269120996167391811494,
            16613192070063761288309728170854288326687115836661424178284218714126906747158
        );

        uint256 num = 99;  // Wrong value
        uint256 den = 77;

        bool result = homework.rationalAdd(A, B, num, den);
        assertFalse(result, "Invalid proof should return false");
    }

    // ============================================================
    // Problem 2: Matrix Multiplication Tests
    // ============================================================

    function testMatmul3x3ValidProof() public view {
        // Matrix: [[1,2,3], [4,5,6], [7,8,9]]
        // Secret s: [2, 3, 5] (committed as EC points)
        // Expected o: [23, 53, 83]

        uint256[] memory matrix = new uint256[](9);
        matrix[0] = 1;
        matrix[1] = 2;
        matrix[2] = 3;
        matrix[3] = 4;
        matrix[4] = 5;
        matrix[5] = 6;
        matrix[6] = 7;
        matrix[7] = 8;
        matrix[8] = 9;

        Homework5.ECPoint[] memory s = new Homework5.ECPoint[](3);
        s[0] = Homework5.ECPoint(
            1368015179489954701390400359078579693043519447331113978918064868415326638035,
            9918110051302171585080402603319702774565515993150576347155970296011118125764
        );
        s[1] = Homework5.ECPoint(
            3353031288059533942658390886683067124040920775575537747144343083137631628272,
            19321533766552368860946552437480515441416830039777911637913418824951667761761
        );
        s[2] = Homework5.ECPoint(
            10744596414106452074759370245733544594153395043370666422502510773307029471145,
            848677436511517736191562425154572367705380862894644942948681172815252343932
        );

        uint256[] memory o = new uint256[](3);
        o[0] = 23;
        o[1] = 53;
        o[2] = 83;

        bool result = homework.matmul(matrix, 3, s, o);
        assertTrue(result, "Valid matrix multiplication proof should return true");
    }

    function testMatmulInvalidProof() public view {
        // Same matrix and s, but wrong o values
        uint256[] memory matrix = new uint256[](9);
        matrix[0] = 1;
        matrix[1] = 2;
        matrix[2] = 3;
        matrix[3] = 4;
        matrix[4] = 5;
        matrix[5] = 6;
        matrix[6] = 7;
        matrix[7] = 8;
        matrix[8] = 9;

        Homework5.ECPoint[] memory s = new Homework5.ECPoint[](3);
        s[0] = Homework5.ECPoint(
            1368015179489954701390400359078579693043519447331113978918064868415326638035,
            9918110051302171585080402603319702774565515993150576347155970296011118125764
        );
        s[1] = Homework5.ECPoint(
            3353031288059533942658390886683067124040920775575537747144343083137631628272,
            19321533766552368860946552437480515441416830039777911637913418824951667761761
        );
        s[2] = Homework5.ECPoint(
            10744596414106452074759370245733544594153395043370666422502510773307029471145,
            848677436511517736191562425154572367705380862894644942948681172815252343932
        );

        uint256[] memory o = new uint256[](3);
        o[0] = 99;  // Wrong values
        o[1] = 99;
        o[2] = 99;

        bool result = homework.matmul(matrix, 3, s, o);
        assertFalse(result, "Invalid matrix multiplication proof should return false");
    }

    function testMatmulInvalidDimensions() public {
        // Test with mismatched dimensions
        uint256[] memory matrix = new uint256[](4); // Should be 9 for 3x3
        Homework5.ECPoint[] memory s = new Homework5.ECPoint[](3);
        uint256[] memory o = new uint256[](3);

        vm.expectRevert("Invalid matrix dimensions");
        homework.matmul(matrix, 3, s, o);
    }

    function testMatmulEmptyMatrix() public {
        uint256[] memory matrix = new uint256[](0);
        Homework5.ECPoint[] memory s = new Homework5.ECPoint[](0);
        uint256[] memory o = new uint256[](0);

        vm.expectRevert("Matrix cannot be empty");
        homework.matmul(matrix, 0, s, o);
    }

    // ============================================================
    // Helper Function Tests
    // ============================================================

    function testModExp() public view {
        // Test basic modular exponentiation
        uint256 result = homework.modExp(2, 3, 5); // 2^3 mod 5 = 8 mod 5 = 3
        assertEq(result, 3);

        // Test another case
        result = homework.modExp(3, 4, 7); // 3^4 mod 7 = 81 mod 7 = 4
        assertEq(result, 4);
    }

    function testModInv() public view {
        uint256 CURVE_ORDER = 21888242871839275222246405745257275088548364400416034343698204186575808495617;

        // Test that modInv actually computes multiplicative inverse
        uint256 a = 7;
        uint256 result = homework.modInv(a);
        assertEq(mulmod(a, result, CURVE_ORDER), 1, "a * a^(-1) should equal 1 mod CURVE_ORDER");

        // Test with another value
        a = 12345;
        result = homework.modInv(a);
        assertEq(mulmod(a, result, CURVE_ORDER), 1, "a * a^(-1) should equal 1 mod CURVE_ORDER");
    }
}
