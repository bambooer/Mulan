# Verify that POSIX shell metacharacters in output paths are passed literally.
if(WIN32)
  return()
endif()

set(work "${CMAKE_CURRENT_BINARY_DIR}/shell_quote")
file(REMOVE_RECURSE "${work}")
file(MAKE_DIRECTORY "${work}")
set(output "${work}/out$(touch injected).out")
execute_process(
  COMMAND "${MUC}" build "${ENTRY}" -o "${output}" --cc "${CC}"
  WORKING_DIRECTORY "${work}"
  RESULT_VARIABLE status OUTPUT_VARIABLE stdout ERROR_VARIABLE stderr)
if(NOT status STREQUAL "0")
  message(FATAL_ERROR "build failed (${status})\n${stdout}\n${stderr}")
endif()
if(EXISTS "${work}/injected")
  message(FATAL_ERROR "shell command substitution was executed")
endif()
if(NOT EXISTS "${output}")
  message(FATAL_ERROR "output path containing shell metacharacters was not created")
endif()
file(REMOVE_RECURSE "${work}")
