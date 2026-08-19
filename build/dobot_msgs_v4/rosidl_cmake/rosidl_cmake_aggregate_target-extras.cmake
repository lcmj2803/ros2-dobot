# generated from rosidl_cmake/cmake/rosidl_cmake_aggregate_target-extras.cmake.in

# Create a convenience aggregate target dobot_msgs_v4::dobot_msgs_v4
# that links all generated interface targets, so downstream packages can use
# a single modern CMake target name instead of ${dobot_msgs_v4_TARGETS}.
if(dobot_msgs_v4_TARGETS AND NOT TARGET dobot_msgs_v4::dobot_msgs_v4)
  add_library(dobot_msgs_v4::dobot_msgs_v4 INTERFACE IMPORTED)
  set_target_properties(dobot_msgs_v4::dobot_msgs_v4 PROPERTIES
    INTERFACE_LINK_LIBRARIES "${dobot_msgs_v4_TARGETS}")
endif()
