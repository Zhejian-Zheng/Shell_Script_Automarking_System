#!/bin/dash

# ====================================
# test_give_submit.sh
# Test the give-submit command.
# Written by: Zhejian Zheng
# Date: 2024-07-06
# ====================================

PATH="$PATH:$(pwd)"

# Test function
run_test() {
    test_name="$1"
    command="$2"
    expected_output="$3"
    expected_exit_code="$4"

    # remove the give directory
    rm -rf .give

    # Create dummy test files
    mkdir -p test
    echo "Test file" > test/test_file.sh
    echo "test1|1|2|" > test/test.autotests
    echo "marking|1|2||100" > test/test.automarking

    # add a test assignment
    ./give-add test_assignment test/test_file.sh test/test.autotests test/test.automarking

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

    echo "Passed test: $test_name \n"
    return 0
}

# Create a test file
echo "Test file content" > test_file.txt

# Test 1: Missing arguments
run_test "Test_1 give-submit (Missing arguments)" \
    "./give-submit test_assignment z1234567" \
    "usage: give-submit <assignment> <zid> <filename>" \
    1

# Test 2: Invalid zid
run_test "Test_2 give-submit (Invalid zid)" \
    "./give-submit test_assignment invalid_zid test_file.txt" \
    "give-submit: invalid zid: invalid_zid" \
    1

# Test 3: Nonexistent assignment
run_test "Test_3 give-submit (Nonexistent assignment)" \
    "./give-submit nonexistent_assignment z1234567 test_file.txt" \
    "give-submit: assignment nonexistent_assignment not found" \
    1

# Test 4: Nonexistent file
run_test "Test_4 give-submit (Nonexistent file)" \
    "./give-submit test_assignment z1234567 nonexistent_file.txt" \
    "give-submit: nonexistent_file.txt: No such file or directory" \
    1

echo "All tests completed."

rm -f expected.txt actual.txt test_file.txt
rm -rf test