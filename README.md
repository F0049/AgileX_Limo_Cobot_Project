# AgileX_Limo_MyCobot_m5_280_Project
Run these commands in 3 seperate terminals:

~/start_limo_cobot_slam.sh

rosrun tf static_transform_publisher 0 0 0 0 0 0 laser_link laser_frame 100

sudo chmod 666 /dev/ydlidar /dev/ttyUSB* && roslaunch ydlidar_ros_driver lidar.launch
