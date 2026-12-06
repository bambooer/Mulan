# Verify that `muc test` rejects a failing test and reports it.
file(REMOVE_RECURSE "${WORK}")
file(MAKE_DIRECTORY "${WORK}/suite")
file(WRITE "${WORK}/suite/test_always_fails.mu"
     "unit test_always_fails;\nint main() { return 7; }\n")
execute_process(
  COMMAND "${MUC}" test "${WORK}/suite" --cc "${CC}"
  RESULT_VARIABLE status
  OUTPUT_VARIABLE output
  ERROR_VARIABLE errors)
if(status EQUAL 0)
  message(FATAL_ERROR "muc test accepted a failing test:\n${output}\n${errors}")
endif()
string(FIND "${output}" "FAIL" found)
if(found EQUAL -1)
  message(FATAL_ERROR "muc test did not report the failure:\n${output}\n${errors}")
endif()
