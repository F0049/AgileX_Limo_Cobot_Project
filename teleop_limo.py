#!/usr/bin/env python3

import sys
import select
import termios
import tty

import rclpy
from rclpy.node import Node
from geometry_msgs.msg import Twist


HELP = """
LIMO Keyboard Teleoperation
----------------------------
        w
    a   s   d

w : Forward
s : Backward
a : Turn left
d : Turn right
x : Stop
q : Quit

Press Ctrl+C to exit.
"""


class LimoTeleop(Node):

    def __init__(self):
        super().__init__('limo_keyboard_teleop')

        self.publisher = self.create_publisher(
            Twist,
            '/cmd_vel',
            10
        )

        self.linear_speed = 0.5
        self.angular_speed = 0.5

    def move(self, linear, angular):
        msg = Twist()

        msg.linear.x = linear
        msg.angular.z = angular

        self.publisher.publish(msg)

    def stop(self):
        self.move(0.0, 0.0)


def get_key(settings):
    tty.setraw(sys.stdin.fileno())

    key = sys.stdin.read(1)

    termios.tcsetattr(
        sys.stdin,
        termios.TCSADRAIN,
        settings
    )

    return key


def main():

    rclpy.init()

    node = LimoTeleop()

    settings = termios.tcgetattr(sys.stdin)

    print(HELP)

    try:

        while rclpy.ok():

            key = get_key(settings)

            if key == 'w':
                node.move(
                    node.linear_speed,
                    0.0
                )

            elif key == 's':
                node.move(
                    -node.linear_speed,
                    0.0
                )

            elif key == 'a':
                node.move(
                    0.0,
                    node.angular_speed
                )

            elif key == 'd':
                node.move(
                    0.0,
                    -node.angular_speed
                )

            elif key == 'x':
                node.stop()

            elif key == 'q':
                node.stop()
                break

            else:
                node.stop()

    except KeyboardInterrupt:
        pass

    finally:
        node.stop()

        termios.tcsetattr(
            sys.stdin,
            termios.TCSADRAIN,
            settings
        )

        node.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
