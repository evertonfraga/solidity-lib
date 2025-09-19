# ECDSA384 Gas Testing with Foundry

This directory contains Foundry-based tests for the ECDSA384 library with comprehensive gas reporting and optimization tracking.

## Overview

The ECDSA384 library is a highly optimized implementation for ECDSA verification over 384-bit curves, currently consuming approximately **8.9 million gas** per verification call. This test suite provides detailed gas analysis to help optimize the library further.

## Test Structure

### Gas Benchmarking Tests
- `testGas_SECP384r1_ValidSignature()` - Tests valid signature verification (~8.91M gas)
- `testGas_SECP384r1_InvalidSignature()` - Tests invalid signature verification (~8.93M gas)  
- `testGas_BrainpoolP384r1_ValidSignature()` - Tests BrainpoolP384r1 curve (~8.90M gas)
- `testGas_WithoutHashing()` - Tests pre-hashed message verification (~8.86M gas)

### Edge Case Gas Tests
- `testGas_ZeroR()` - Tests zero R value (early exit, ~78K gas)
- `testGas_ZeroS()` - Tests zero S value (early exit, ~71K gas)
- `testGas_InvalidCurvePoint()` - Tests invalid curve point (early exit, ~79K gas)

### Comprehensive Functional Tests
- All original Hardhat test cases ported to Foundry
- Maintains 100% test coverage
- Includes fuzz testing for message variations

## Gas Analysis Results

Based on the current test results:

| Operation | Gas Usage | Notes |
|-----------|-----------|-------|
| Valid SECP384r1 Signature | ~8.91M | Full verification path |
| Invalid SECP384r1 Signature | ~8.93M | Full verification path |
| BrainpoolP384r1 Signature | ~8.90M | Different curve parameters |
| Pre-hashed Message | ~8.86M | Skips SHA-256 hashing |
| Zero R/S (Early Exit) | ~71-78K | Input validation failure |
| Invalid Curve Point | ~79K | Curve validation failure |

## Running Gas Tests

### Quick Commands
```bash
# Run all ECDSA384 tests with gas reporting
npm run test:ecdsa384:gas

# Run with detailed output
npm run test:ecdsa384:gas:detailed

# Run all Foundry tests
npm run test:foundry:gas

# Run specific gas tests only
forge test --match-test testGas_ --gas-report -vv
```

### Manual Commands
```bash
# Basic gas reporting
forge test --gas-report -vv

# Detailed gas reporting with traces
forge test --gas-report -vvv

# Run specific test contract
forge test --match-contract ECDSA384Test --gas-report -vv

# Run with specific gas limit
forge test --gas-report --gas-limit 30000000 -vv
```

## Optimization Opportunities

Based on gas analysis, potential optimization areas:

1. **Early Exit Optimizations**: The library already implements good early exits for invalid inputs (71-79K gas vs 8.9M gas)

2. **Curve Parameter Caching**: Pre-hashed messages save ~50K gas, suggesting SHA-256 overhead

3. **Memory Layout**: The library uses efficient memory management with U512 operations

4. **Precompute Tables**: The 6-bit precompute table approach is already optimized

## Continuous Integration

The gas tests can be integrated into CI/CD pipelines to track gas usage over time:

```bash
# Generate gas report for CI
forge test --gas-report --json > gas-report.json

# Compare with baseline
forge test --gas-report | grep "ECDSA384Mock"
```

## File Structure

```
test/foundry/
├── ECDSA384.t.sol              # Main test file
├── contracts/                  # Copied contract dependencies
│   ├── libs/crypto/ECDSA384.sol
│   ├── mock/libs/crypto/ECDSA384Mock.sol
│   ├── libs/bn/U512.sol
│   └── libs/utils/MemoryUtils.sol
└── README.md                   # This file
```

## Configuration

The Foundry configuration is optimized for gas testing:

- **Optimizer**: Enabled with 200 runs
- **Solidity Version**: 0.8.21 (compatible with existing contracts)
- **Gas Limit**: 30M (sufficient for ECDSA384 operations)
- **Gas Reports**: Focused on ECDSA384Mock contract

## Contributing

When adding new gas tests:

1. Follow the naming convention: `testGas_<TestCase>()`
2. Use descriptive test names that indicate the scenario
3. Include both positive and negative test cases
4. Document expected gas ranges in comments
5. Run full test suite to ensure no regressions

## Troubleshooting

### Common Issues

1. **Compilation Errors**: Ensure all dependencies are copied to the test directory
2. **Gas Limit Exceeded**: Increase gas limit in foundry.toml if needed
3. **Version Conflicts**: The test setup uses isolated contract copies to avoid version conflicts

### Performance Tips

- Use `--match-test testGas_` to run only gas tests
- Use `-vv` for optimal output verbosity
- Run tests in parallel when possible
- Cache compilation results between runs