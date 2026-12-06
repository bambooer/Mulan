# A bare output name must run from the current directory and preserve the child's status.
file(MAKE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/local_exit")
execute_process(
  COMMAND "${MUC}" build "${ENTRY}" -o "exit_status${EXT}" --cc "${CC}" --run
  WORKING_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/local_exit"
  RESULT_VARIABLE status OUTPUT_VARIABLE output ERROR_VARIABLE errors)
if(NOT status STREQUAL "23")
  message(FATAL_ERROR "expected exit 23, got ${status}\n${output}\n${errors}")
endif()
