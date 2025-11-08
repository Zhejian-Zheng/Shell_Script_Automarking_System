#!/bin/dash

# ====================================
# test_give_summary.sh
# Test the give-summary command.
# Written by: Zhejian Zheng
# Date: 2024-07-06
# ====================================

PATH="$PATH:$(pwd)"

# Test function
run_test() {
    test_name="$1"
    setup="$2"
    expected_output="$3"
    expected_exit_code="$4"

    # remove the give directory
    rm -rf .give

    # Set up the test environment
    if [ -n "$setup" ]; then
        # Execute setup commands directly
        $setup
    fi

    echo "Running test: $test_name"
    actual_output=$(./give-summary 2>&1)
    actual_exit_code=$?

    echo "$expected_output" > expected.txt
    echo "$actual_output" > actual.txt

    if ! diff expected.txt actual.txt >/dev/null 2>&1; then
        echo "Failed test: $test_name"
        echo "Output mismatch:"
        echo "Here is your output"
        cat actual.txt
        echo ""
        echo "Here is the expected output"
        cat expected.txt
        diff expected.txt actual.txt
        return 1
    fi

    if [ "$actual_exit_code" -ne "$expected_exit_code" ]; then
        echo "Failed test: $test_name"
        echo "Expected exit code: $expected_exit_code, got: $actual_exit_code"
        return 1
    fi

    echo "Passed test: $test_name \n"
    return 0
}

# Test 1: No .give directory
run_test "Test_1 give-summary (No give directory)" \
    "" \
    "give-summary: give directory .give not found" \
    1

# Test 2: Empty .give directory
run_test "Test_2 give-summary (Empty give directory)" \
    "mkdir .give" \
    "no assignments" \
    0

# Test 3: One assignment, no submissions
run_test "Test_3 give-summary (One assignment, no submissions)" \
    "mkdir -p .give/assignment1" \
    "assignment assignment1: submissions from 0 students" \
    0

# Test 4: One assignment, one submission
run_test "Test_4 give-summary (One assignment, one submission)" \
    "mkdir -p .give/assignment1/student1" \
    "assignment assignment1: submissions from 1 students" \
    0

# Test 5: Multiple assignments, multiple submissions
run_test "Test_5 give-summary (Multiple assignments, multiple submissions)" \
    "mkdir -p .give/assignment1/z1111111 .give/assignment1/z2222222 .give/assignment2/z1111111" \
    "assignment assignment1: submissions from 2 students
assignment assignment2: submissions from 1 students" \
    0

echo "All tests completed."

rm -f expected.txt actual.txt
rm -rf .give