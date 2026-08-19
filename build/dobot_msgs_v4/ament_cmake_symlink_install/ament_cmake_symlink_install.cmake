# generated from
# ament_cmake_core/cmake/symlink_install/ament_cmake_symlink_install.cmake.in

# create empty symlink install manifest before starting install step
file(WRITE "${CMAKE_CURRENT_BINARY_DIR}/symlink_install_manifest.txt")

#
# Reimplement CMake install(DIRECTORY) command to use symlinks instead of
# copying resources.
#
# :param cmake_current_source_dir: The CMAKE_CURRENT_SOURCE_DIR when install
#   was invoked
# :type cmake_current_source_dir: string
# :param ARGN: the same arguments as the CMake install command.
# :type ARGN: various
#
function(ament_cmake_symlink_install_directory cmake_current_source_dir)
  cmake_parse_arguments(ARG "OPTIONAL" "DESTINATION" "DIRECTORY;PATTERN;PATTERN_EXCLUDE" ${ARGN})
  if(ARG_UNPARSED_ARGUMENTS)
    message(FATAL_ERROR "ament_cmake_symlink_install_directory() called with "
      "unused/unsupported arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  # make destination absolute path and ensure that it exists
  if(NOT IS_ABSOLUTE "${ARG_DESTINATION}")
    set(ARG_DESTINATION "/home/lcmj2803/dobot_ws/install/dobot_msgs_v4/${ARG_DESTINATION}")
  endif()
  if(NOT EXISTS "${ARG_DESTINATION}")
    file(MAKE_DIRECTORY "${ARG_DESTINATION}")
  endif()

  # default pattern to include
  if(NOT ARG_PATTERN)
    set(ARG_PATTERN "*")
  endif()

  # iterate over directories
  foreach(dir ${ARG_DIRECTORY})
    # make dir an absolute path
    if(NOT IS_ABSOLUTE "${dir}")
      set(dir "${cmake_current_source_dir}/${dir}")
    endif()

    if(EXISTS "${dir}")
      # if directory has no trailing slash
      # append folder name to destination
      set(destination "${ARG_DESTINATION}")
      string(LENGTH "${dir}" length)
      math(EXPR offset "${length} - 1")
      string(SUBSTRING "${dir}" ${offset} 1 dir_last_char)
      if(NOT dir_last_char STREQUAL "/")
        get_filename_component(destination_name "${dir}" NAME)
        set(destination "${destination}/${destination_name}")
      else()
        # remove trailing slash
        string(SUBSTRING "${dir}" 0 ${offset} dir)
      endif()
      
      # Create destination directory.
      # This does *not* solve the problem of empty directories WITHIN the install tree,
      # but does make sure that the top-level directory specified by the caller gets created.
      file(MAKE_DIRECTORY "${destination}")

      # glob recursive files
      set(relative_files "")
      foreach(pattern ${ARG_PATTERN})
        file(
          GLOB_RECURSE
          include_files
          RELATIVE "${dir}"
          "${dir}/${pattern}"
        )
        if(NOT include_files STREQUAL "")
          list(APPEND relative_files ${include_files})
        endif()
      endforeach()
      foreach(pattern ${ARG_PATTERN_EXCLUDE})
        file(
          GLOB_RECURSE
          exclude_files
          RELATIVE "${dir}"
          "${dir}/${pattern}"
        )
        if(NOT exclude_files STREQUAL "")
          list(REMOVE_ITEM relative_files ${exclude_files})
        endif()
      endforeach()
      list(SORT relative_files)

      foreach(relative_file ${relative_files})
        set(absolute_file "${dir}/${relative_file}")
        # determine link name for file including destination path
        set(symlink "${destination}/${relative_file}")

        # ensure that destination exists
        get_filename_component(symlink_dir "${symlink}" PATH)
        if(NOT EXISTS "${symlink_dir}")
          file(MAKE_DIRECTORY "${symlink_dir}")
        endif()

        _ament_cmake_symlink_install_create_symlink("${absolute_file}" "${symlink}")
      endforeach()
    else()
      if(NOT ARG_OPTIONAL)
        message(FATAL_ERROR
          "ament_cmake_symlink_install_directory() can't find '${dir}'")
      endif()
    endif()
  endforeach()
endfunction()

#
# Reimplement CMake install(FILES) command to use symlinks instead of copying
# resources.
#
# :param cmake_current_source_dir: The CMAKE_CURRENT_SOURCE_DIR when install
#   was invoked
# :type cmake_current_source_dir: string
# :param ARGN: the same arguments as the CMake install command.
# :type ARGN: various
#
function(ament_cmake_symlink_install_files cmake_current_source_dir)
  cmake_parse_arguments(ARG "OPTIONAL" "DESTINATION;RENAME" "FILES" ${ARGN})
  if(ARG_UNPARSED_ARGUMENTS)
    message(FATAL_ERROR "ament_cmake_symlink_install_files() called with "
      "unused/unsupported arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  # make destination an absolute path and ensure that it exists
  if(NOT IS_ABSOLUTE "${ARG_DESTINATION}")
    set(ARG_DESTINATION "/home/lcmj2803/dobot_ws/install/dobot_msgs_v4/${ARG_DESTINATION}")
  endif()
  if(NOT EXISTS "${ARG_DESTINATION}")
    file(MAKE_DIRECTORY "${ARG_DESTINATION}")
  endif()

  if(ARG_RENAME)
    list(LENGTH ARG_FILES file_count)
    if(NOT file_count EQUAL 1)
    message(FATAL_ERROR "ament_cmake_symlink_install_files() called with "
      "RENAME argument but not with a single file")
    endif()
  endif()

  # iterate over files
  foreach(file ${ARG_FILES})
    # make file an absolute path
    if(NOT IS_ABSOLUTE "${file}")
      set(file "${cmake_current_source_dir}/${file}")
    endif()

    if(EXISTS "${file}")
      # determine link name for file including destination path
      get_filename_component(filename "${file}" NAME)
      if(NOT ARG_RENAME)
        set(symlink "${ARG_DESTINATION}/${filename}")
      else()
        set(symlink "${ARG_DESTINATION}/${ARG_RENAME}")
      endif()
      _ament_cmake_symlink_install_create_symlink("${file}" "${symlink}")
    else()
      if(NOT ARG_OPTIONAL)
        message(FATAL_ERROR
          "ament_cmake_symlink_install_files() can't find '${file}'")
      endif()
    endif()
  endforeach()
endfunction()

#
# Reimplement CMake install(PROGRAMS) command to use symlinks instead of copying
# resources.
#
# :param cmake_current_source_dir: The CMAKE_CURRENT_SOURCE_DIR when install
#   was invoked
# :type cmake_current_source_dir: string
# :param ARGN: the same arguments as the CMake install command.
# :type ARGN: various
#
function(ament_cmake_symlink_install_programs cmake_current_source_dir)
  cmake_parse_arguments(ARG "OPTIONAL" "DESTINATION" "PROGRAMS" ${ARGN})
  if(ARG_UNPARSED_ARGUMENTS)
    message(FATAL_ERROR "ament_cmake_symlink_install_programs() called with "
      "unused/unsupported arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  # make destination an absolute path and ensure that it exists
  if(NOT IS_ABSOLUTE "${ARG_DESTINATION}")
    set(ARG_DESTINATION "/home/lcmj2803/dobot_ws/install/dobot_msgs_v4/${ARG_DESTINATION}")
  endif()
  if(NOT EXISTS "${ARG_DESTINATION}")
    file(MAKE_DIRECTORY "${ARG_DESTINATION}")
  endif()

  # iterate over programs
  foreach(file ${ARG_PROGRAMS})
    # make file an absolute path
    if(NOT IS_ABSOLUTE "${file}")
      set(file "${cmake_current_source_dir}/${file}")
    endif()

    if(EXISTS "${file}")
      # determine link name for file including destination path
      get_filename_component(filename "${file}" NAME)
      set(symlink "${ARG_DESTINATION}/${filename}")
      _ament_cmake_symlink_install_create_symlink("${file}" "${symlink}")
    else()
      if(NOT ARG_OPTIONAL)
        message(FATAL_ERROR
          "ament_cmake_symlink_install_programs() can't find '${file}'")
      endif()
    endif()
  endforeach()
endfunction()

#
# Reimplement CMake install(TARGETS) command to use symlinks instead of copying
# resources.
#
# :param TARGET_FILES: the absolute files, replacing the name of targets passed
#   in as TARGETS
# :type TARGET_FILES: list of files
# :param ARGN: the same arguments as the CMake install command except that
#   keywords identifying the kind of type and the DESTINATION keyword must be
#   joined with an underscore, e.g. ARCHIVE_DESTINATION.
# :type ARGN: various
#
function(ament_cmake_symlink_install_targets)
  cmake_parse_arguments(ARG "OPTIONAL" "ARCHIVE_DESTINATION;DESTINATION;LIBRARY_DESTINATION;RUNTIME_DESTINATION"
    "TARGETS;TARGET_FILES" ${ARGN})
  if(ARG_UNPARSED_ARGUMENTS)
    message(FATAL_ERROR "ament_cmake_symlink_install_targets() called with "
      "unused/unsupported arguments: ${ARG_UNPARSED_ARGUMENTS}")
  endif()

  # iterate over target files
  foreach(file ${ARG_TARGET_FILES})
    if(NOT IS_ABSOLUTE "${file}")
      message(FATAL_ERROR "ament_cmake_symlink_install_targets() target file "
        "'${file}' must be an absolute path")
    endif()

    # determine destination of file based on extension
    set(destination "")
    get_filename_component(fileext "${file}" EXT)
    if(fileext STREQUAL ".a" OR fileext STREQUAL ".lib")
      set(destination "${ARG_ARCHIVE_DESTINATION}")
    elseif(fileext STREQUAL ".dylib" OR fileext MATCHES "\\.so(\\.[0-9]+)?(\\.[0-9]+)?(\\.[0-9]+)?$")
      set(destination "${ARG_LIBRARY_DESTINATION}")
    elseif(fileext STREQUAL "" OR fileext STREQUAL ".dll" OR fileext STREQUAL ".exe")
      set(destination "${ARG_RUNTIME_DESTINATION}")
    endif()
    if(destination STREQUAL "")
      set(destination "${ARG_DESTINATION}")
    endif()

    # make destination an absolute path and ensure that it exists
    if(NOT IS_ABSOLUTE "${destination}")
      set(destination "/home/lcmj2803/dobot_ws/install/dobot_msgs_v4/${destination}")
    endif()
    if(NOT EXISTS "${destination}")
      file(MAKE_DIRECTORY "${destination}")
    endif()

    if(EXISTS "${file}")
      # determine link name for file including destination path
      get_filename_component(filename "${file}" NAME)
      set(symlink "${destination}/${filename}")
      _ament_cmake_symlink_install_create_symlink("${file}" "${symlink}")
    else()
      if(NOT ARG_OPTIONAL)
        message(FATAL_ERROR
          "ament_cmake_symlink_install_targets() can't find '${file}'")
      endif()
    endif()
  endforeach()
endfunction()

function(_ament_cmake_symlink_install_create_symlink absolute_file symlink)
  # register symlink for being removed during install step
  file(APPEND "${CMAKE_CURRENT_BINARY_DIR}/symlink_install_manifest.txt"
    "${symlink}\n")

  # avoid any work if correct symlink is already in place
  if(EXISTS "${symlink}" AND IS_SYMLINK "${symlink}")
    get_filename_component(destination "${symlink}" REALPATH)
    get_filename_component(real_absolute_file "${absolute_file}" REALPATH)
    if(destination STREQUAL real_absolute_file)
      message(STATUS "Up-to-date symlink: ${symlink}")
      return()
    endif()
  endif()

  message(STATUS "Symlinking: ${symlink}")
  if(EXISTS "${symlink}" OR IS_SYMLINK "${symlink}")
    file(REMOVE "${symlink}")
  endif()

  execute_process(
    COMMAND "/usr/bin/cmake" "-E" "create_symlink"
      "${absolute_file}"
      "${symlink}"
  )
  # the CMake command does not provide a return code so check manually
  if(NOT EXISTS "${symlink}" OR NOT IS_SYMLINK "${symlink}")
    get_filename_component(destination "${symlink}" REALPATH)
    message(FATAL_ERROR
      "Could not create symlink '${symlink}' pointing to '${absolute_file}'")
  endif()
endfunction()

# end of template

message(STATUS "Execute custom install script")

# begin of custom install code

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/rosidl_interfaces/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/rosidl_interfaces")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/rosidl_interfaces/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/rosidl_interfaces")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_c/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.h")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_c/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.h")

# install(FILES "/opt/ros/humble/lib/python3.10/site-packages/ament_package/template/environment_hook/library_path.sh" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/opt/ros/humble/lib/python3.10/site-packages/ament_package/template/environment_hook/library_path.sh" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/library_path.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/library_path.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_fastrtps_c/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN_EXCLUDE" "*.cpp")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_fastrtps_c/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN_EXCLUDE" "*.cpp")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_cpp/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.hpp")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_cpp/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.hpp")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_fastrtps_cpp/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN_EXCLUDE" "*.cpp")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_fastrtps_cpp/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN_EXCLUDE" "*.cpp")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_introspection_c/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.h")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_introspection_c/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.h")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_introspection_cpp/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.hpp")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_typesupport_introspection_cpp/dobot_msgs_v4/" "DESTINATION" "include/dobot_msgs_v4/dobot_msgs_v4" "PATTERN" "*.hpp")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/pythonpath.sh" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/pythonpath.sh" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/pythonpath.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/pythonpath.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_python/dobot_msgs_v4/dobot_msgs_v4.egg-info/" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4-0.0.0-py3.10.egg-info")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_python/dobot_msgs_v4/dobot_msgs_v4.egg-info/" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4-0.0.0-py3.10.egg-info")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_py/dobot_msgs_v4/" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4" "PATTERN_EXCLUDE" "*.pyc" "PATTERN_EXCLUDE" "__pycache__")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_py/dobot_msgs_v4/" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4" "PATTERN_EXCLUDE" "*.pyc" "PATTERN_EXCLUDE" "__pycache__")

# install("TARGETS" "dobot_msgs_v4__rosidl_typesupport_fastrtps_c__pyext" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4")
include("/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_symlink_install_targets_0_${CMAKE_INSTALL_CONFIG_NAME}.cmake")

# install("TARGETS" "dobot_msgs_v4__rosidl_typesupport_introspection_c__pyext" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4")
include("/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_symlink_install_targets_1_${CMAKE_INSTALL_CONFIG_NAME}.cmake")

# install("TARGETS" "dobot_msgs_v4__rosidl_typesupport_c__pyext" "DESTINATION" "local/lib/python3.10/dist-packages/dobot_msgs_v4")
include("/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_symlink_install_targets_2_${CMAKE_INSTALL_CONFIG_NAME}.cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/rust_packages/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/rust_packages")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/rust_packages/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/rust_packages")

# install(DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_rs/dobot_msgs_v4/rust" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_directory("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" DIRECTORY "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_generator_rs/dobot_msgs_v4/rust" "DESTINATION" "share/dobot_msgs_v4")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/msg/RobotStatus.idl" "DESTINATION" "share/dobot_msgs_v4/msg")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/msg/RobotStatus.idl" "DESTINATION" "share/dobot_msgs_v4/msg")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/msg/ToolVectorActual.idl" "DESTINATION" "share/dobot_msgs_v4/msg")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/msg/ToolVectorActual.idl" "DESTINATION" "share/dobot_msgs_v4/msg")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EnableRobot.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EnableRobot.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DisableRobot.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DisableRobot.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ClearError.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ClearError.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SpeedFactor.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SpeedFactor.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/User.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/User.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Tool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Tool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RobotMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RobotMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetPayload.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetPayload.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DOInstant.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DOInstant.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolDO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolDO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolDOInstant.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolDOInstant.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AOInstant.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AOInstant.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AccJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AccJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AccL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AccL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/VelJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/VelJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/VelL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/VelL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CP.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CP.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/PowerOn.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/PowerOn.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RunScript.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RunScript.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Stop.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Stop.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Pause.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Pause.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Continue.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Continue.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/PositiveKin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/PositiveKin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/InverseKin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/InverseKin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetCollisionLevel.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetCollisionLevel.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetAngle.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetAngle.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetPose.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetPose.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EmergencyStop.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EmergencyStop.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ModbusRTUCreate.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ModbusRTUCreate.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ModbusCreate.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ModbusCreate.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ModbusClose.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ModbusClose.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInBits.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInBits.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInRegs.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInRegs.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetCoils.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetCoils.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetCoils.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetCoils.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetHoldRegs.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetHoldRegs.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetHoldRegs.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetHoldRegs.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetSafeSkin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetSafeSkin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelJointMovJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelJointMovJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MoveJog.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MoveJog.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StopMoveJog.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StopMoveJog.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DOGroup.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DOGroup.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/BrakeControl.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/BrakeControl.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StartDrag.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StartDrag.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EnableSafeSkin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EnableSafeSkin.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetStartPose.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetStartPose.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StartPath.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StartPath.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/InverseSolution.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/InverseSolution.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetErrorID.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetErrorID.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolDI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolDI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/AI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolAI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ToolAI.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DIGroup.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DIGroup.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StopDrag.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StopDrag.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DragSensivity.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DragSensivity.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetDO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetDO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetAO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetAO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetDOGroup.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetDOGroup.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetTool485.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetTool485.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetSafeWallEnable.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetSafeWallEnable.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetToolPower.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetToolPower.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetToolMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetToolMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetBackDistance.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetBackDistance.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetPostCollisionMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetPostCollisionMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CalcUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CalcUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CalcTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CalcTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInputBool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInputBool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInputInt.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInputInt.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInputFloat.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetInputFloat.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetOutputBool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetOutputBool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetOutputInt.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetOutputInt.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetOutputFloat.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetOutputFloat.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetOutputBool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetOutputBool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetOutputInt.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetOutputInt.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetOutputFloat.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetOutputFloat.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovLIO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovLIO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovJIO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/MovJIO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Arc.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Arc.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Circle.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/Circle.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovJTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovJTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovLTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovLTool.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovJUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovJUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovLUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RelMovLUser.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetCurrentCommandId.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetCurrentCommandId.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ServoJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ServoJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ServoP.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ServoP.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/TcpDashboard.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/TcpDashboard.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EnableFTSensor.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EnableFTSensor.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SixForceHome.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SixForceHome.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetForce.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetForce.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ForceDriveMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ForceDriveMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ForceDriveSpeed.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ForceDriveSpeed.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCForceMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCForceMode.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetDeviation.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetDeviation.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetForceLimit.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetForceLimit.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetMass.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetMass.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetStiffness.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetStiffness.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetDamping.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetDamping.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCOff.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCOff.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetForceSpeedLimit.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetForceSpeedLimit.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetForce.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCSetForce.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetFCCollision.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetFCCollision.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCCollisionSwitch.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/FCCollisionSwitch.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetWorkZoneEnable.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/SetWorkZoneEnable.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetToolDO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetToolDO.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ResetRobot.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/ResetRobot.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RunTo.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RunTo.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StartRTOffset.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/StartRTOffset.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EndRTOffset.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/EndRTOffset.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetError.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetError.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DOGroupDEC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DOGroupDEC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetDOGroupDEC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/GetDOGroupDEC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DIGroupDEC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/DIGroupDEC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RequestControl.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/RequestControl.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CheckOddMovL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CheckOddMovL.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CheckOddMovJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CheckOddMovJ.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CheckOddMovC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_adapter/dobot_msgs_v4/srv/CheckOddMovC.idl" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/msg/RobotStatus.msg" "DESTINATION" "share/dobot_msgs_v4/msg")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/msg/RobotStatus.msg" "DESTINATION" "share/dobot_msgs_v4/msg")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/msg/ToolVectorActual.msg" "DESTINATION" "share/dobot_msgs_v4/msg")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/msg/ToolVectorActual.msg" "DESTINATION" "share/dobot_msgs_v4/msg")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EnableRobot.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EnableRobot.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableRobot_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableRobot_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableRobot_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableRobot_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DisableRobot.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DisableRobot.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DisableRobot_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DisableRobot_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DisableRobot_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DisableRobot_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ClearError.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ClearError.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ClearError_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ClearError_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ClearError_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ClearError_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SpeedFactor.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SpeedFactor.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SpeedFactor_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SpeedFactor_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SpeedFactor_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SpeedFactor_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/User.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/User.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/User_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/User_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/User_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/User_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Tool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Tool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Tool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Tool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Tool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Tool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RobotMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RobotMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RobotMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RobotMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RobotMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RobotMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetPayload.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetPayload.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPayload_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPayload_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPayload_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPayload_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DOInstant.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DOInstant.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOInstant_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOInstant_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOInstant_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOInstant_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolDO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolDO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolDOInstant.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolDOInstant.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDOInstant_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDOInstant_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDOInstant_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDOInstant_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AOInstant.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AOInstant.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AOInstant_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AOInstant_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AOInstant_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AOInstant_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AccJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AccJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AccL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AccL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AccL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/VelJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/VelJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/VelL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/VelL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/VelL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CP.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CP.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CP_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CP_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CP_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CP_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/PowerOn.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/PowerOn.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PowerOn_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PowerOn_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PowerOn_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PowerOn_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RunScript.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RunScript.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunScript_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunScript_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunScript_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunScript_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Stop.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Stop.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Stop_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Stop_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Stop_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Stop_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Pause.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Pause.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Pause_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Pause_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Pause_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Pause_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Continue.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Continue.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Continue_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Continue_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Continue_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Continue_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/PositiveKin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/PositiveKin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PositiveKin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PositiveKin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PositiveKin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/PositiveKin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/InverseKin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/InverseKin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseKin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseKin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseKin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseKin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetCollisionLevel.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetCollisionLevel.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCollisionLevel_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCollisionLevel_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCollisionLevel_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCollisionLevel_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetAngle.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetAngle.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAngle_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAngle_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAngle_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAngle_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetPose.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetPose.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetPose_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetPose_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetPose_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetPose_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EmergencyStop.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EmergencyStop.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EmergencyStop_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EmergencyStop_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EmergencyStop_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EmergencyStop_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ModbusRTUCreate.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ModbusRTUCreate.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusRTUCreate_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusRTUCreate_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusRTUCreate_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusRTUCreate_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ModbusCreate.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ModbusCreate.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusCreate_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusCreate_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusCreate_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusCreate_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ModbusClose.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ModbusClose.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusClose_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusClose_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusClose_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ModbusClose_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInBits.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInBits.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInBits_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInBits_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInBits_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInBits_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInRegs.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInRegs.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInRegs_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInRegs_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInRegs_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInRegs_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetCoils.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetCoils.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCoils_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCoils_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCoils_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCoils_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetCoils.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetCoils.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCoils_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCoils_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCoils_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetCoils_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetHoldRegs.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetHoldRegs.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetHoldRegs_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetHoldRegs_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetHoldRegs_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetHoldRegs_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetHoldRegs.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetHoldRegs.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetHoldRegs_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetHoldRegs_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetHoldRegs_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetHoldRegs_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetSafeSkin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetSafeSkin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeSkin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeSkin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeSkin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeSkin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelJointMovJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelJointMovJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelJointMovJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelJointMovJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelJointMovJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelJointMovJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MoveJog.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MoveJog.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MoveJog_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MoveJog_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MoveJog_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MoveJog_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StopMoveJog.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StopMoveJog.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopMoveJog_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopMoveJog_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopMoveJog_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopMoveJog_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DOGroup.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DOGroup.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroup_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroup_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroup_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroup_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/BrakeControl.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/BrakeControl.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/BrakeControl_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/BrakeControl_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/BrakeControl_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/BrakeControl_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StartDrag.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StartDrag.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartDrag_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartDrag_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartDrag_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartDrag_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EnableSafeSkin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EnableSafeSkin.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableSafeSkin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableSafeSkin_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableSafeSkin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableSafeSkin_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetStartPose.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetStartPose.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetStartPose_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetStartPose_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetStartPose_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetStartPose_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StartPath.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StartPath.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartPath_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartPath_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartPath_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartPath_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/InverseSolution.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/InverseSolution.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseSolution_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseSolution_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseSolution_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/InverseSolution_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetErrorID.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetErrorID.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetErrorID_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetErrorID_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetErrorID_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetErrorID_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolDI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolDI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolDI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/AI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/AI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolAI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ToolAI.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolAI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolAI_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolAI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ToolAI_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DIGroup.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DIGroup.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroup_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroup_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroup_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroup_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StopDrag.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StopDrag.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopDrag_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopDrag_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopDrag_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StopDrag_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DragSensivity.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DragSensivity.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DragSensivity_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DragSensivity_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DragSensivity_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DragSensivity_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetDO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetDO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetAO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetAO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetAO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetDOGroup.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetDOGroup.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroup_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroup_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroup_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroup_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetTool485.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetTool485.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool485_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool485_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool485_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool485_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetSafeWallEnable.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetSafeWallEnable.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeWallEnable_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeWallEnable_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeWallEnable_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetSafeWallEnable_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetToolPower.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetToolPower.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolPower_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolPower_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolPower_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolPower_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetToolMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetToolMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetToolMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetBackDistance.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetBackDistance.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetBackDistance_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetBackDistance_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetBackDistance_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetBackDistance_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetPostCollisionMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetPostCollisionMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPostCollisionMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPostCollisionMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPostCollisionMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetPostCollisionMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CalcUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CalcUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CalcTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CalcTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CalcTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInputBool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInputBool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputBool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputBool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputBool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputBool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInputInt.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInputInt.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputInt_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputInt_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputInt_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputInt_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInputFloat.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetInputFloat.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputFloat_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputFloat_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputFloat_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetInputFloat_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetOutputBool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetOutputBool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputBool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputBool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputBool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputBool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetOutputInt.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetOutputInt.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputInt_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputInt_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputInt_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputInt_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetOutputFloat.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetOutputFloat.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputFloat_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputFloat_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputFloat_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetOutputFloat_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetOutputBool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetOutputBool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputBool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputBool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputBool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputBool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetOutputInt.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetOutputInt.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputInt_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputInt_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputInt_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputInt_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetOutputFloat.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetOutputFloat.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputFloat_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputFloat_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputFloat_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetOutputFloat_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovLIO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovLIO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovLIO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovLIO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovLIO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovLIO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovJIO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/MovJIO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJIO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJIO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJIO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/MovJIO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Arc.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Arc.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Arc_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Arc_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Arc_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Arc_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Circle.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/Circle.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Circle_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Circle_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Circle_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/Circle_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovJTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovJTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovLTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovLTool.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLTool_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLTool_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovJUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovJUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovJUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovLUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RelMovLUser.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLUser_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RelMovLUser_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetCurrentCommandId.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetCurrentCommandId.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCurrentCommandId_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCurrentCommandId_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCurrentCommandId_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetCurrentCommandId_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ServoJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ServoJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ServoP.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ServoP.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoP_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoP_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoP_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ServoP_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/TcpDashboard.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/TcpDashboard.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/TcpDashboard_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/TcpDashboard_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/TcpDashboard_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/TcpDashboard_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EnableFTSensor.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EnableFTSensor.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableFTSensor_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableFTSensor_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableFTSensor_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EnableFTSensor_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SixForceHome.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SixForceHome.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SixForceHome_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SixForceHome_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SixForceHome_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SixForceHome_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetForce.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetForce.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetForce_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetForce_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetForce_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetForce_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ForceDriveMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ForceDriveMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ForceDriveSpeed.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ForceDriveSpeed.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveSpeed_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveSpeed_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveSpeed_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ForceDriveSpeed_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCForceMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCForceMode.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCForceMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCForceMode_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCForceMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCForceMode_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetDeviation.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetDeviation.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDeviation_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDeviation_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDeviation_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDeviation_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetForceLimit.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetForceLimit.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceLimit_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceLimit_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceLimit_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceLimit_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetMass.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetMass.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetMass_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetMass_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetMass_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetMass_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetStiffness.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetStiffness.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetStiffness_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetStiffness_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetStiffness_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetStiffness_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetDamping.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetDamping.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDamping_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDamping_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDamping_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetDamping_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCOff.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCOff.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCOff_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCOff_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCOff_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCOff_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetForceSpeedLimit.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetForceSpeedLimit.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceSpeedLimit_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceSpeedLimit_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceSpeedLimit_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForceSpeedLimit_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetForce.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCSetForce.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForce_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForce_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForce_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCSetForce_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetFCCollision.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetFCCollision.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetFCCollision_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetFCCollision_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetFCCollision_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetFCCollision_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCCollisionSwitch.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/FCCollisionSwitch.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCCollisionSwitch_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCCollisionSwitch_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCCollisionSwitch_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/FCCollisionSwitch_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetWorkZoneEnable.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/SetWorkZoneEnable.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetWorkZoneEnable_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetWorkZoneEnable_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetWorkZoneEnable_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/SetWorkZoneEnable_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetToolDO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetToolDO.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetToolDO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetToolDO_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetToolDO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetToolDO_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ResetRobot.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/ResetRobot.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ResetRobot_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ResetRobot_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ResetRobot_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/ResetRobot_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RunTo.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RunTo.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunTo_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunTo_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunTo_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RunTo_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StartRTOffset.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/StartRTOffset.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartRTOffset_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartRTOffset_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartRTOffset_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/StartRTOffset_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EndRTOffset.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/EndRTOffset.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EndRTOffset_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EndRTOffset_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EndRTOffset_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/EndRTOffset_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetError.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetError.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetError_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetError_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetError_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetError_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DOGroupDEC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DOGroupDEC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroupDEC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroupDEC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroupDEC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DOGroupDEC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetDOGroupDEC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/GetDOGroupDEC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroupDEC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroupDEC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroupDEC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/GetDOGroupDEC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DIGroupDEC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/DIGroupDEC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroupDEC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroupDEC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroupDEC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/DIGroupDEC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RequestControl.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/RequestControl.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RequestControl_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RequestControl_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RequestControl_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/RequestControl_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CheckOddMovL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CheckOddMovL.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovL_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovL_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CheckOddMovJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CheckOddMovJ.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovJ_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovJ_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CheckOddMovC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/srv/CheckOddMovC.srv" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovC_Request.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/srv/CheckOddMovC_Response.msg" "DESTINATION" "share/dobot_msgs_v4/srv")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/package_run_dependencies/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/package_run_dependencies")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/package_run_dependencies/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/package_run_dependencies")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/parent_prefix_path/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/parent_prefix_path")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/parent_prefix_path/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/parent_prefix_path")

# install(FILES "/opt/ros/humble/share/ament_cmake_core/cmake/environment_hooks/environment/ament_prefix_path.sh" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/opt/ros/humble/share/ament_cmake_core/cmake/environment_hooks/environment/ament_prefix_path.sh" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/ament_prefix_path.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/ament_prefix_path.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(FILES "/opt/ros/humble/share/ament_cmake_core/cmake/environment_hooks/environment/path.sh" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/opt/ros/humble/share/ament_cmake_core/cmake/environment_hooks/environment/path.sh" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/path.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/path.dsv" "DESTINATION" "share/dobot_msgs_v4/environment")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.bash" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.bash" "DESTINATION" "share/dobot_msgs_v4")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.sh" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.sh" "DESTINATION" "share/dobot_msgs_v4")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.zsh" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.zsh" "DESTINATION" "share/dobot_msgs_v4")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.dsv" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/local_setup.dsv" "DESTINATION" "share/dobot_msgs_v4")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/package.dsv" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_environment_hooks/package.dsv" "DESTINATION" "share/dobot_msgs_v4")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/packages/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/packages")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_index/share/ament_index/resource_index/packages/dobot_msgs_v4" "DESTINATION" "share/ament_index/resource_index/packages")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_dependencies/ament_cmake_export_dependencies-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_dependencies/ament_cmake_export_dependencies-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_include_directories/ament_cmake_export_include_directories-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_include_directories/ament_cmake_export_include_directories-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_libraries/ament_cmake_export_libraries-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_libraries/ament_cmake_export_libraries-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_targets/ament_cmake_export_targets-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_export_targets/ament_cmake_export_targets-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake_export_typesupport_targets-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake_export_typesupport_targets-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake_export_typesupport_libraries-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake_export_typesupport_libraries-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake_aggregate_target-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/rosidl_cmake/rosidl_cmake_aggregate_target-extras.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_core/dobot_msgs_v4Config.cmake" "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_core/dobot_msgs_v4Config-version.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_core/dobot_msgs_v4Config.cmake" "/home/lcmj2803/dobot_ws/build/dobot_msgs_v4/ament_cmake_core/dobot_msgs_v4Config-version.cmake" "DESTINATION" "share/dobot_msgs_v4/cmake")

# install(FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/package.xml" "DESTINATION" "share/dobot_msgs_v4")
ament_cmake_symlink_install_files("/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4" FILES "/home/lcmj2803/dobot_ws/src/DOBOT_6Axis_ROS2_V4/dobot_msgs_v4/package.xml" "DESTINATION" "share/dobot_msgs_v4")
