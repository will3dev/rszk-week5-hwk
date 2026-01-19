## Foundry

**Foundry is a blazing fast, portable and modular toolkit for Ethereum application development written in Rust.**

Foundry consists of:

-   **Forge**: Ethereum testing framework (like Truffle, Hardhat and DappTools).
-   **Cast**: Swiss army knife for interacting with EVM smart contracts, sending transactions and getting chain data.
-   **Anvil**: Local Ethereum node, akin to Ganache, Hardhat Network.
-   **Chisel**: Fast, utilitarian, and verbose solidity REPL.

## Documentation

https://book.getfoundry.sh/

## Usage

### Build

```shell
$ forge build
```

### Test

```shell
$ forge test
```

### Format

```shell
$ forge fmt
```

### Gas Snapshots

```shell
$ forge snapshot
```

### Anvil

```shell
$ anvil
```

### Deploy

```shell
$ forge script script/Counter.s.sol:CounterScript --rpc-url <your_rpc_url> --private-key <your_private_key>
```

### Cast

```shell
$ cast <subcommand>
```

### Help

```shell
$ forge --help
$ anvil --help
$ cast --help
```



## Implementation

This repo will implement a solidity verifier that checks to see that the submitter knows the original two points that add up to a provided rational number.

The general process will work as follows:

1. User submits point A, B, numerator, denominator.
2. Function performs point addition of A & B
3. Function generates point by calculating (num/den) * G.
4. Finally the function checks to see if the two values are correct.

The formula for deriving the result of A + B:

lambda = (y_2 - y_1)/(x_2 - x_1)
x_3 = lamnda^2 - x_1 - x_2
y_3 = lambda(x_1 - x_3) - y_1

The computation for determining the point on the curve for the rational number:

inv_den = den^(curve_order - 2) mod curve_order (using modExp precompile at address 5)
scalar = num * inv_den mod curve_order (using mulmod)
result = scalar * G (using ecMul precompile at address 7)


# Field modulus (for coordinates)
   p = 21888242871839275222246405745257275088696311157297823662689037894645226208583
   
   # Curve order (for scalars) - this is what you use for modular arithmetic on scalars
   curve_order = 21888242871839275222246405745257275088548364400416034343698204186575808495617
   
   # Generator point G
   G = (1, 2)