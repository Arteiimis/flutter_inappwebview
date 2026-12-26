# Called by CMakeLists.txt at build time. Requiring both the version stamp and
# a key file catches a partially extracted package left by an interrupted run.
if(NOT NUGET OR NOT EXISTS "${NUGET}")
  message(FATAL_ERROR "NuGet is not installed: ${NUGET}")
endif()

foreach(spec IN LISTS SPECS)
  string(REPLACE "|" ";" fields "${spec}")
  list(GET fields 0 package)
  list(GET fields 1 version)
  list(GET fields 2 marker)
  set(package_dir "${PACKAGES_DIR}/${package}")
  set(stamp "${package_dir}/.nuget-${version}.stamp")
  set(marker_path "${package_dir}/${marker}")
  if(EXISTS "${stamp}" AND EXISTS "${marker_path}")
    continue()
  endif()
  if(EXISTS "${package_dir}")
    # NuGet reports an existing output directory as already installed instead
    # of replacing missing or stale files.
    file(REMOVE_RECURSE "${package_dir}")
  endif()
  execute_process(
    COMMAND "${NUGET}" install "${package}" -Version "${version}" -ExcludeVersion -OutputDirectory "${PACKAGES_DIR}"
    RESULT_VARIABLE result
  )
  if(NOT result EQUAL 0)
    message(FATAL_ERROR "NuGet install failed for ${package} ${version}: ${result}")
  endif()
  if(NOT EXISTS "${marker_path}")
    message(FATAL_ERROR "NuGet package ${package} ${version} is missing ${marker}")
  endif()
  file(WRITE "${stamp}" "${version}\n")
endforeach()
