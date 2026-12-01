# Builds the Mulan ABI probe to an object, links it with the C helper, and runs it.
# `muc build` is expected to fail at link time (the C symbols are not part of the Mulan
# program); the object file is what the C link step consumes.
execute_process(
  COMMAND "${MUC}" build "${SOURCE_DIR}/abi_probe.mu" -o "${BIN_DIR}/abi_probe.exe"
          --cc "${CC}"
  RESULT_VARIABLE muc_status
  OUTPUT_VARIABLE muc_out
  ERROR_VARIABLE muc_err)
if(NOT EXISTS "${BIN_DIR}/abi_probe.exe.o")
  message(FATAL_ERROR "muc did not produce abi_probe.exe.o:\n${muc_out}\n${muc_err}")
endif()
execute_process(
  COMMAND "${CC}" "${BIN_DIR}/abi_probe.exe.o" "${SOURCE_DIR}/helper.c"
          -o "${BIN_DIR}/abi_probe.exe"
  RESULT_VARIABLE link_status)
if(NOT link_status EQUAL 0)
  message(FATAL_ERROR "C link failed: ${link_status}")
endif()
execute_process(COMMAND "${BIN_DIR}/abi_probe.exe" RESULT_VARIABLE run_status)
if(NOT run_status EQUAL 0)
  message(FATAL_ERROR "ABI probe failed with exit code ${run_status}")
endif()
