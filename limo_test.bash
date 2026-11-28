#!/bin/bash

# 加载 bashrc 以便使用其中的 ROS 选择功能
source ~/.bashrc

# 函数：通过rosversion命令检测当前的ROS版本
detect_ros_version() {
  if command -v rosversion > /dev/null; then
    ROS_VERSION_DETECTED=$(rosversion -d)
    case $ROS_VERSION_DETECTED in
      "noetic")
        export ROS_VERSION_CHOICE="noetic"
        ;;
      "foxy")
        export ROS_VERSION_CHOICE="foxy"
        ;;
      "humble")
        export ROS_VERSION_CHOICE="humble"
        ;;
      "melodic")
        export ROS_VERSION_CHOICE="melodic"
        ;;
      *)
        echo "检测到未知的ROS版本：$ROS_VERSION_DETECTED，退出。"
        exit 1
        ;;
    esac
  else
    echo "rosversion命令未找到，可能未安装ROS，退出。"
    exit 1
  fi

  echo "检测到的ROS版本为：$ROS_VERSION_CHOICE"
}

# 函数：加载相应的ROS环境
source_ros_environment() {
  source /opt/ros/$ROS_VERSION_CHOICE/setup.bash
  if [[ "$ROS_VERSION_CHOICE" == "noetic" || "$ROS_VERSION_CHOICE" == "melodic" ]]; then
    source ~/agilex_ws/devel/setup.bash
  else
    source ~/agilex_ws/install/setup.bash
  fi
}

# 启动roscore并等待5秒（仅在ROS1环境下）
start_roscore() {
  if [[ "$ROS_VERSION_CHOICE" == "noetic" || "$ROS_VERSION_CHOICE" == "melodic" ]]; then
    gnome-terminal --tab -- bash -c "roscore; exec bash"
    sleep 5  # 等待roscore启动
  fi
}

# 选择是否在新终端中执行特定命令，包括安装命令
execute_special_command() {
  echo "是否需要在新终端中执行指定命令？(yes/no)"
  read execute
  if [[ "$execute" == "yes" || "$execute" == "y" ]]; then
    # 执行安装命令
    gnome-terminal -- bash -c "
      echo '正在安装 ros-foxy-rmw-cyclonedds-cpp...';
      sudo apt install ros-foxy-rmw-cyclonedds-cpp -y;
      echo '安装完成！';

      # 执行指定的命令
      bash <(curl https://app.theconstructsim.com/rrl-setup.sh) partner:aeb45934-3d6e-4fa8-916c-2fe42e175a9f:0c9ab6e3579f4d2fb090e0c3cd17c9eaERlDrAOsEavv7vITyuM6N27mZcIyElVfiPQ9JiqO;
      exec bash"
  else
    echo "跳过执行特定命令"
  fi
}

# 调用函数检测和加载ROS版本
detect_ros_version
source_ros_environment

# 启动roscore
start_roscore

# 启动第一个launch文件，根据ROS版本选择不同指令
gnome-terminal --tab -- bash -c "
  if [ \"\$ROS_VERSION_CHOICE\" == \"noetic\" ]; then
      roslaunch limo_bringup limo_start.launch;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"foxy\" ]; then
      ros2 launch limo_bringup limo_start.launch.py;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"humble\" ]; then
      ros2 launch limo_bringup limo_start.launch.py;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"melodic\" ]; then
      roslaunch limo_bringup limo_start.launch;
  fi;
  exec bash"

# 启动第二个launch文件，根据ROS版本选择不同指令
gnome-terminal --tab -- bash -c "
  if [ \"\$ROS_VERSION_CHOICE\" == \"noetic\" ]; then
      roslaunch astra_camera dabai_u3.launch;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"foxy\" ]; then
      ros2 launch orbbec_camera dabai.launch.py;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"humble\" ]; then
      ros2 launch orbbec_camera dabai.launch.py;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"melodic\" ]; then
      roslaunch astra_camera dabai_u3.launch;
  fi;
  exec bash"

# 启动第三个launch文件，根据ROS版本选择不同指令
gnome-terminal --tab -- bash -c "
  if [ \"\$ROS_VERSION_CHOICE\" == \"noetic\" ]; then
      roslaunch limo_bringup limo_teletop_keyboard.launch;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"foxy\" ]; then
      ros2 run teleop_twist_keyboard teleop_twist_keyboard;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"humble\" ]; then
      ros2 run teleop_twist_keyboard teleop_twist_keyboard;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"melodic\" ]; then
      roslaunch limo_bringup limo_teletop_keyboard.launch;
  fi;
  exec bash"

# 启动第四个launch文件，根据ROS版本选择不同指令
gnome-terminal --tab -- bash -c "
  if [ \"\$ROS_VERSION_CHOICE\" == \"noetic\" ]; then
      roslaunch limo_bringup lidar_rviz.launch;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"foxy\" ]; then
      ros2 launch limo_bringup cartographer.launch.py;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"humble\" ]; then
      ros2 launch limo_bringup limo_cartographer.launch.py;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"melodic\" ]; then
      roslaunch limo_bringup lidar_rviz.launch;
  fi;
  exec bash"

# 启动第五个launch文件（rqt_image_view），根据ROS版本选择不同指令
gnome-terminal --tab -- bash -c "
  if [ \"\$ROS_VERSION_CHOICE\" == \"noetic\" ]; then
      rosrun rqt_image_view rqt_image_view;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"foxy\" ]; then
      ros2 run rqt_image_view rqt_image_view;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"humble\" ]; then
      ros2 run rqt_image_view rqt_image_view;
  elif [ \"\$ROS_VERSION_CHOICE\" == \"melodic\" ]; then
      rosrun rqt_image_view rqt_image_view;
  fi;
  exec bash"

# 调用函数执行指定命令
execute_special_command

