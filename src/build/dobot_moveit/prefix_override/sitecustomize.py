import sys
if sys.prefix == '/usr':
    sys.real_prefix = sys.prefix
    sys.prefix = sys.exec_prefix = '/home/lcmj2803/dobot_ws/src/install/dobot_moveit'
