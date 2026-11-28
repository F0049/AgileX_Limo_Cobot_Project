#!/usr/bin/env python3
import rospy
import cv2
from sensor_msgs.msg import Image
from std_msgs.msg import String
from cv_bridge import CvBridge
from ultralytics import YOLO

class YoloDetectorNode:
    def __init__(self):
        rospy.init_node("yolo_detector_node", anonymous=True)
        self.bridge = CvBridge()
        # yolov8n.pt auto-downloads (~6MB) on first run; fast on Jetson/CPU
        self.model = YOLO("yolov8n.pt")

        # Auto-detect whether Orbbec uses /camera/color/image_raw or /camera/rgb/image_raw
        self.image_topic = rospy.get_param("~image_topic", "/camera/color/image_raw")
        self.img_pub = rospy.Publisher("/yolo/image_annotated", Image, queue_size=1)
        self.det_pub = rospy.Publisher("/yolo/detections", String, queue_size=10)

        rospy.Subscriber(self.image_topic, Image, self.image_callback, queue_size=1, buff_size=2**24)
        rospy.loginfo(f"YOLO node listening on {self.image_topic}...")

    def image_callback(self, msg):
        try:
            cv_image = self.bridge.imgmsg_to_cv2(msg, "bgr8")
        except Exception as e:
            rospy.logerr(f"CvBridge error: {e}")
            return

        results = self.model(cv_image, conf=0.45, verbose=False)
        annotated_frame = results[0].plot()

        # Publish detected object names & confidence
        detected_items = []
        for box in results[0].boxes:
            cls_id = int(box.cls[0])
            label = self.model.names[cls_id]
            conf = float(box.conf[0])
            detected_items.append(f"{label}:{conf:.2f}")

        if detected_items:
            self.det_pub.publish(", ".join(detected_items))

        # Publish annotated video feed for RViz
        out_msg = self.bridge.cv2_to_imgmsg(annotated_frame, "bgr8")
        out_msg.header = msg.header
        self.img_pub.publish(out_msg)

if __name__ == "__main__":
    try:
        YoloDetectorNode()
        rospy.spin()
    except rospy.ROSInterruptException:
        pass
