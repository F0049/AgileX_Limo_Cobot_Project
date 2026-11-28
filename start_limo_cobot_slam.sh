#!/bin/bash

# Clean up any stale ROS/sensor processes before launching
pkill -9 -f "ros|ydlidar|astra|orbbec|sync_plan|yolo_ros_node" 2>/dev/null
sleep 2

source /opt/ros/noetic/setup.bash
source ~/agilex_ws/devel/setup.bash

# Ensure USB permissions for myCobot and LiDAR
sudo chmod 666 /dev/ttyACM0 /dev/ydlidar /dev/ttyUSB* 2>/dev/null

# Trap Ctrl+C to cleanly shut down all background nodes
trap 'echo "Shutting down all LIMO Cobot nodes..."; kill $(jobs -p) 2>/dev/null; exit' SIGINT SIGTERM

echo "[1/7] Starting LIMO Base (Chassis + IMU)..."
roslaunch limo_bringup limo_start.launch pub_odom_tf:=false > /tmp/limo_base.log 2>&1 &
sleep 3

echo "[2/7] Starting YDLIDAR (/scan)..."
roslaunch ydlidar_ros_driver lidar.launch > /tmp/ydlidar.log 2>&1 &
sleep 2

echo "[3/7] Starting Orbbec DaBai Depth/RGB Camera..."
roslaunch astra_camera dabai_u3.launch > /tmp/camera.log 2>&1 &
sleep 4

echo "[4/7] Starting Gmapping 2D SLAM..."
roslaunch limo_bringup limo_gmapping.launch > /tmp/slam.log 2>&1 &
sleep 3

echo "[5/7] Starting MoveIt + RViz for Unified LIMO-myCobot..."
roslaunch limo_cobot_moveit_config demo.launch moveit_controller_manager:=fake > /tmp/moveit.log 2>&1 &
sleep 5

echo "[6/7] Starting Physical myCobot M5 Trajectory Bridge..."
rosrun mycobot_280_moveit sync_plan.py _port:=/dev/ttyACM0 _baud:=115200 > /tmp/mycobot_sync.log 2>&1 &
sleep 2

echo "[7/7] Starting YOLO Object Detection Node..."
# If your camera uses /camera/rgb/image_raw instead of /camera/color/image_raw, change the topic below
python3 ~/yolo_ros_node.py _image_topic:=/camera/color/image_raw > /tmp/yolo.log 2>&1 &
sleep 2

echo "=========================================================="
echo "All systems running! Open a spare terminal for:"
echo "  - Driving:    rosrun teleop_twist_keyboard teleop_twist_keyboard.py"
echo "  - Detections: rostopic echo /yolo/detections"
echo "  - Save Map:   rosrun map_server map_saver -f ~/my_map"
echo "Press Ctrl+C in this window to stop everything."
echo "=========================================================="

wait
