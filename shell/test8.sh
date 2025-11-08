#!/bin/dash

# ====================================
# test1.sh
# Test the give-mark command.
# Written by: Zhejian Zheng
# Date: 2024 7/7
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
run_test "Test_1 give-mark (No arguments)" \
    "./give-mark" \
    "./give-add lab1 t/multiply.sh t/multiply.autotests t/multiply.automarking" \
    "usage: give-mark <assignment>" \
    1

#test 2: No give
run_test "Test_1 give-mark (No arguments)" \
    "./give-mark lab1" \
    "rm -rf .give" \
    "give-mark: give directory .give not found" \
    1

#test 3: No assignment
    run_test "Test_1 give-mark (No arguments)" \
    "./give-mark lab2" \
    "./give-add lab1 t/multiply.sh t/multiply.autotests t/multiply.automarking \
     ./give-submit lab1 z1111111 t/multiply.sh" \
    "give-mark: assignment lab2 not found" \
    1