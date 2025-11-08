#!/bin/dash

# ====================================
# test_give_rm.sh
# Test the give-rm command.
# Written by: Zhejian Zheng
# Date: 2024-07-06
# ====================================

PATH="$PATH:$(pwd)"

# Test function
run_test() {
    test_name="$1"
    command="$2"
    setup="$3"
    expected_output="$4"
    expected_exit_code="$5"

    # Remove the give directory
    rm -rf .give

    if [ -n "$setup" ]; then
        # Execute setup commands directly
        $setup
    fi

    echo "Running test: $test_name"
    actual_output=$(sh -c "$command" 2>&1)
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

    echo "Passed test: $test_name"
    echo ""
    return 0
}

# Test 1: No arguments
run_test "Test_1 give-rm (No arguments)" \
    "./give-rm" \
    "" \
    "usage: give-rm <assignment>" \
    1

# Test 2: Assignment not found
run_test "Test_2 give-rm (Assignment not found)" \
    "./give-rm non_existent_assignment" \
    "mkdir -p .give/assignment1" \
    "give-rm: assignment non_existent_assignment not found" \
    1

# Test 3: Remove existing assignment
run_test "Test_3 give-rm (Remove existing assignment)" \
    "./give-rm assignment1" \
    "mkdir -p .give/assignment1" \
    "assignment assignment1 removed" \
    0

# Test 4: Remove assignment with submissions
run_test "Test_4 give-rm (Remove assignment with submissions)" \
    "./give-rm assignment1" \
    "mkdir -p .give/assignment1/z1234567 && echo 'test' > .give/assignment1/z1234567/submission.txt" \
    "assignment assignment1 removed" \
    0

# Test 5: Remove assignment when multiple assignments exist
run_test "Test_5 give-rm (Remove assignment when multiple assignments exist)" \
    "./give-rm assignment2" \
    "mkdir -p .give/assignment1 .give/assignment2 .give/assignment3" \
    "assignment assignment2 removed" \
    0

# Test 6: Verify other assignments remain after removal
run_test "Test_6 give-rm (Verify other assignments remain after removal)" \
    "./give-rm assignment2 && ls .give" \
    "mkdir -p .give/assignment1 .give/assignment2 .give/assignment3" \
    "assignment assignment2 removed
assignment1
assignment3" \
    0

echo "All tests completed."

rm -f expected.txt actual.txt
rm -rf .give