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
    command="$2"
    setup="$3"
    expected_output="$4"
    expected_exit_code="$5"

    # remove the give directory
    rm -rf .give

    # Set up the test environment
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
run_test "Test_1 give-status (No arguments)" \
    "./give-status" \
    "" \
    "usage: give-status <zid>" \
    1

# Test 2: Invalid zid
run_test "Test_2 give-status (Invalid zid)" \
    "./give-status invalid_zid" \
    "" \
    "give-status: invalid zid: invalid_zid" \
    1

# Test 3: Valid zid, no submissions
run_test "Test_3 give-status (Valid zid, no submissions)" \
    "./give-status z1234567" \
    "mkdir -p .give/assignment1/z7654321" \
    "no submissions for z1234567" \
    0

# Test 4: Valid zid, one submission
run_test "Test_4 give-status (Valid zid, one submission)" \
    "./give-status z1234567" \
    "mkdir -p .give/assignment1/z1234567 && echo 'submission 1: hello.sh 1 bytes @ 2024-07-06' > .give/assignment1/z1234567/_RECORD" \
    "* 1 submissions for assignment1
submission 1: hello.sh 1 bytes @ 2024-07-06" \
    0


rm -f expected.txt actual.txt
rm -rf .give
