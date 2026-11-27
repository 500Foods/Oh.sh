#!/usr/bin/env bash
set -uo pipefail

TEST_FILE="tests/oh.bats"
TEST_IDS=("01" "02" "03" "04" "05" "06" "07" "08" "09" "10" "11" "12")

echo "Running golden tests: ${TEST_IDS[*]}"
echo "========================================"

passed=0
failed=0
missing=0

for id in "${TEST_IDS[@]}"; do
    printf "Test %s ... " "$id"
    
    output=$(bats --filter "$id" "$TEST_FILE" 2>&1)
    bats_exit=$?
    
    if [[ $bats_exit -ne 0 ]]; then
        echo "❌ FAIL"
        printf '%s\n' "----------------------------------------" "$output" "----------------------------------------"
        ((failed++))
    elif echo "$output" | grep -qE '1\.\.0|0\.\.0|no tests? matched|0 tests'; then
        echo "❌ MISSING"
        ((missing++))
    elif echo "$output" | grep -qE 'ok [0-9]+'; then
        echo "✅ PASS"
        ((passed++))
    else
        echo "❓ UNKNOWN"
        ((missing++))
    fi
done

echo "========================================"
echo "Summary: $passed passed, $failed failed, $missing missing (expected ${#TEST_IDS[@]})"

if [[ $failed -eq 0 && $missing -eq 0 && $passed -eq ${#TEST_IDS[@]} ]]; then
    echo "✅ All golden tests successful!"
    exit 0
else
    echo "❌ Some tests failed or are missing"
    exit 1
fi
