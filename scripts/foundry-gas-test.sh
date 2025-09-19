#!/bin/bash

# ECDSA384 Gas Testing Script for Foundry
echo "🔍 ECDSA384 Gas Analysis with Foundry"
echo "======================================"

# Check if forge is available
if ! command -v forge &> /dev/null; then
    echo "❌ Error: Foundry (forge) is not installed or not in PATH"
    echo "Please install Foundry: https://book.getfoundry.sh/getting-started/installation"
    exit 1
fi

# Build contracts first
echo "🔨 Building contracts..."
if ! forge build; then
    echo "❌ Build failed. Please check compilation errors."
    exit 1
fi

echo ""
echo "🧪 Running ECDSA384 Gas Tests..."
echo "=================================="

# Run tests with gas reporting
forge test --match-contract ECDSA384Test --gas-report -vv

echo ""
echo "📊 Gas Analysis Summary"
echo "======================"
echo "Expected gas usage for ECDSA384 operations:"
echo "  • Valid signature verification: ~8.9M gas"
echo "  • Invalid signature (full path): ~8.9M gas"  
echo "  • Early exit (invalid input): ~70-80K gas"
echo ""
echo "🎯 Optimization Commands:"
echo "  • Gas tests only: forge test --match-test testGas_ --gas-report -vv"
echo "  • Detailed traces: forge test --match-contract ECDSA384Test --gas-report -vvv"
echo "  • JSON output: forge test --gas-report --json > gas-report.json"
echo ""
echo "✅ Gas analysis completed!"