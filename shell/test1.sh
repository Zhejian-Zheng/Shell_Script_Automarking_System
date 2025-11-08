#!/bin/dash

# ====================================
# test1.sh
# Test the give-add command.
# Written by: Zhejian Zheng
# Date: 2024 7/6
# ====================================

PATH="$PATH:$(pwd)"

# Test function
run_test() {
    test_name="$1"
    command="$2"

    # remove the give directory
    rm -rf .give

    echo "Running test: $test_name"
    actual_output=$(sh -c "./$command" 2>&1)
    actual_exit_code=$?

    expected_output=$(sh -c "2041 $command" 2>&1)
    expected_exit_code=$?
    echo "$expected_output" > expected.txt
    echo "$actual_output" > actual.txt

    if ! diff expected.txt actual.txt >/dev/null 2>&1; then
        echo "Failed test: $test_name"
        echo "Output mismatch:"
        echo "Here is your output"
        cat actual.txt
        echo ""
        echo "Here is the expect output"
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


# Test 1: Non-existent file
run_test "Test_1 give-add (Non-existent file)" "give-add assignment1 assignment1 test/non_exist.sh test/multiply.autotests test/multiply.automarking"

# Test 2: Invalid testing line, short of "|", should have 3
echo "test1|1|2" > temp.autotests
run_test "Test_2 give-add (Non-existent file short of "\|")" "give-add assignment1 assignment1 test/non_exist.sh temp.autotests test/multiply.automarking"
rm temp.autotests

# Test 3: Invalid testing line, invalid test name
echo "%test1|1|2" > temp.autotests
run_test "Test_3 give-add (Invalid testing line invalid test name)" "give-add assignment1 assignment1 test/non_exist.sh temp.autotests test/multiply.automarking"
rm temp.autotests

# Test 4: Invalid automarking line, short of "|", should have 4
echo "marking|1|2|c|" > temp.automarking
run_test "Test_4 give-add (Invalid automarking line short of "\|")" "give-add assignment1 assignment1 test/non_exist.sh test/multiply.autotests temp.automarking"
rm temp.automarking

# Test 5: Invalid automarking line, invalid mark name
echo "!&#marking|1|2||100" > temp.automarking
run_test "Test_5 give-add (Invalid automarking line)" "give-add assignment1 assignment1 test/non_exist.sh test/multiply.autotests temp.automarking"
rm temp.automarking

echo "All tests completed."

rm expected.txt actual.txt 
