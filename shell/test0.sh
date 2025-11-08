#!/bin/dash

# ====================================
# test0.sh
# Test the give-add command.
# Written by: Zhejian Zheng
# Date: 2024 7/6
# ====================================

PATH="$PATH:$(pwd)"

# Colours for the output
RED='\033[0;31m'



# Test function
run_test() {
    test_name="$1"
    command="$2"

    echo "Running test: $test_name"
    actual_output=$(sh -c "./$command" 2>&1)
    actual_exit_code=$?

    expected_output=$(sh -c "2041 $command" 2>&1)
    expected_exit_code=$?

    echo "$expected_output" > expected.txt
    echo "$actual_output" > actual.txt

    if [ "$expected_output" != "$actual_output" ]; then
        echo "Failed test: $test_name"
        echo "Output mismatch:"
        echo "Here is your output"
        cat actual.txt
        echo ""
        echo "Here is the expect output"
        cat expected.txt
        echo ""
        return 1
    fi

    if [ "$actual_exit_code" -ne "$expected_exit_code" ]; then
        echo "Failed test: $test_name"
        echo "Expected exit code: $expected_exit_code, got: $actual_exit_code"
        echo ""
        return 1
    fi

    echo "Passed test: $test_name \n"
    return 0
}

# Test 1: Incorrect number of arguments
run_test "Test_1 give-add (Incorrect number of arguments)" "give-add assignment1 test/multiply.sh test/multiply.autotests"

# Test 2: Invalid assignment name
run_test "Test_2 give-add (Invalid assignment name start with a number)" "give-add 5assignment1 test/multiply.sh test/multiply.autotests test/multiply.automarking"

# Test 3: Invalid assignment name
run_test "Test_3 give-add (Invalid assignment name start with upper case)" "give-add Assignment1 test/multiply.sh test/multiply.autotests test/multiply.automarking"

# Add more tests as needed

echo "All tests completed."

rm expected.txt actual.txt 
