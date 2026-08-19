# generated from ament/cmake/core/templates/nameConfig.cmake.in

# prevent multiple inclusion
if(_dobot_bringup_v4_CONFIG_INCLUDED)
  # ensure to keep the found flag the same
  if(NOT DEFINED dobot_bringup_v4_FOUND)
    # explicitly set it to FALSE, otherwise CMake will set it to TRUE
    set(dobot_bringup_v4_FOUND FALSE)
  elseif(NOT dobot_bringup_v4_FOUND)
    # use separate condition to avoid uninitialized variable warning
    set(dobot_bringup_v4_FOUND FALSE)
  endif()
  return()
endif()
set(_dobot_bringup_v4_CONFIG_INCLUDED TRUE)

# output package information
if(NOT dobot_bringup_v4_FIND_QUIETLY)
  message(STATUS "Found dobot_bringup_v4: 0.0.0 (${dobot_bringup_v4_DIR})")
endif()

# warn when using a deprecated package
if(NOT "" STREQUAL "")
  set(_msg "Package 'dobot_bringup_v4' is deprecated")
  # append custom deprecation text if available
  if(NOT "" STREQUAL "TRUE")
    set(_msg "${_msg} ()")
  endif()
  # optionally quiet the deprecation message
  if(NOT ${dobot_bringup_v4_DEPRECATED_QUIET})
    message(DEPRECATION "${_msg}")
  endif()
endif()

# flag package as ament-based to distinguish it after being find_package()-ed
set(dobot_bringup_v4_FOUND_AMENT_PACKAGE TRUE)

# include all config extra files
set(_extras "")
foreach(_extra ${_extras})
  include("${dobot_bringup_v4_DIR}/${_extra}")
endforeach()
