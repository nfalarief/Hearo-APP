"""Local web interface for BISINDO and general object detection."""

from __future__ import annotations

import os
import threading
from pathlib import Path

import cv2
import numpy as np
import torch
from flask import Flask, jsonify, render_template, request
from ultralytics import YOLO


ROOT = Path(__file__).resolve().parent
MODEL_DIR = ROOT / "models"
ALPHABET_WEIGHTS = MODEL_DIR / "bisindo_alphabet_10000_best.pt"
FINE_TUNED_RUN_WEIGHTS = ROOT / "runs" / "detect" / "bisindo_alphabet_10000_finetune" / "weights" / "best.pt"
PREVIOUS_ALPHABET_WEIGHTS = ROOT / "runs" / "detect" / "bisindo_alphabet_yolov8n" / "weights" / "best.pt"
LEGACY_BISINDO_WEIGHTS = ROOT / "runs" / "detect" / "bisindo_yolov8n" / "weights" / "best.pt"
OBJECT_WEIGHTS = MODEL_DIR / "yolov8n.pt"
DEVICE = "0" if torch.cuda.is_available() else "cpu"
ENABLE_OBJECT_DETECTION = os.getenv("ENABLE_OBJECT_DETECTION", "true").strip().lower() in (
    "1",
    "true",
    "yes",
)
PRELOAD_MODELS = os.getenv("PRELOAD_MODELS", "false").strip().lower() in ("1", "true", "yes")

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 5 * 1024 * 1024

_bisindo_model: YOLO | None = None
_object_model: YOLO | None = None
_model_lock = threading.Lock()
_inference_lock = threading.Lock()


def get_bisindo_weights() -> Path:
    """Prefer the packaged 10k fine-tuned model, retaining local-run fallbacks."""
    for weights in (
        ALPHABET_WEIGHTS,
        FINE_TUNED_RUN_WEIGHTS,
        PREVIOUS_ALPHABET_WEIGHTS,
        LEGACY_BISINDO_WEIGHTS,
    ):
        if weights.is_file():
            return weights
    return ALPHABET_WEIGHTS


def get_bisindo_model() -> YOLO:
    """Load and cache the BISINDO sign alphabet YOLO model lazily."""
    global _bisindo_model
    if _bisindo_model is None:
        with _model_lock:
            if _bisindo_model is None:
                bisindo_weights = get_bisindo_weights()
                if not bisindo_weights.is_file():
                    raise FileNotFoundError(
                        f"Bobot BISINDO tidak ditemukan: {bisindo_weights}. Jalankan python train.py terlebih dahulu."
                    )
                app.logger.info("Loading BISINDO weights from %s", bisindo_weights)
                _bisindo_model = YOLO(str(bisindo_weights))
    return _bisindo_model


def get_object_model() -> YOLO:
    """Load and cache the general COCO object YOLO model lazily."""
    global _object_model
    if _object_model is None:
        with _model_lock:
            if _object_model is None:
                object_weights = OBJECT_WEIGHTS if OBJECT_WEIGHTS.is_file() else ROOT / "yolov8n.pt"
                if not object_weights.is_file():
                    raise FileNotFoundError(f"Bobot objek COCO tidak ditemukan: {object_weights}")
                app.logger.info("Loading general object weights from %s", object_weights)
                _object_model = YOLO(str(object_weights))
    return _object_model


def get_models() -> tuple[YOLO, YOLO]:
    return get_bisindo_model(), get_object_model()


def _class_name(names, class_id: int) -> str:
    if isinstance(names, dict):
        return str(names.get(class_id, class_id))
    if 0 <= class_id < len(names):
        return str(names[class_id])
    return str(class_id)


def _serialize_result(result, kind: str) -> list[dict]:
    if result.boxes is None:
        return []

    boxes = result.boxes.xyxy.cpu().tolist()
    classes = result.boxes.cls.cpu().tolist()
    confidences = result.boxes.conf.cpu().tolist()
    detections = []
    for box, raw_class_id, confidence in zip(boxes, classes, confidences):
        class_id = int(raw_class_id)
        detections.append(
            {
                "kind": kind,
                "label": _class_name(result.names, class_id),
                "confidence": round(float(confidence), 4),
                "box": [round(float(value), 2) for value in box],
            }
        )
    return detections


@app.get("/")
def index():
    return render_template("index.html")


@app.get("/speech")
def speech_tools():
    return render_template("speech.html")


@app.get("/health")
def health():
    return jsonify(
        {
            "status": "ok",
            "bisindo_ready": get_bisindo_weights().is_file(),
            "objects_enabled": ENABLE_OBJECT_DETECTION,
            "device": "GPU 0" if DEVICE == "0" else "CPU",
        }
    )


@app.get("/api/status")
def status():
    return jsonify(
        {
            "bisindo_ready": get_bisindo_weights().is_file(),
            "objects_ready": ENABLE_OBJECT_DETECTION and OBJECT_WEIGHTS.is_file(),
            "objects_enabled": ENABLE_OBJECT_DETECTION,
            "device": "GPU 0" if DEVICE == "0" else "CPU",
        }
    )


@app.post("/api/detect")
def detect():
    image_file = request.files.get("frame")
    if image_file is None:
        return jsonify({"error": "Frame kamera tidak ditemukan."}), 400

    encoded = np.frombuffer(image_file.read(), dtype=np.uint8)
    frame = cv2.imdecode(encoded, cv2.IMREAD_COLOR)
    if frame is None:
        return jsonify({"error": "Frame kamera tidak dapat dibaca."}), 400

    mode = (request.args.get("mode") or request.form.get("mode") or "").strip().lower()
    include_objects = mode != "bisindo" and ENABLE_OBJECT_DETECTION

    height, width = frame.shape[:2]
    try:
        bisindo_model = get_bisindo_model()
        object_model = get_object_model() if include_objects else None
        with _inference_lock:
            bisindo_result = bisindo_model.predict(frame, conf=0.35, imgsz=640, device=DEVICE, verbose=False)[0]
            object_result = (
                object_model.predict(frame, conf=0.35, imgsz=640, device=DEVICE, verbose=False)[0]
                if object_model is not None
                else None
            )
        detections = _serialize_result(bisindo_result, "bisindo")
        if object_result is not None:
            detections.extend(_serialize_result(object_result, "object"))
        return jsonify({"width": width, "height": height, "detections": detections, "device": DEVICE})
    except Exception as error:  # Return a readable local-app error instead of an empty camera view.
        app.logger.exception("Inference failed")
        return jsonify({"error": str(error)}), 500


if PRELOAD_MODELS:
    try:
        get_bisindo_model()
    except Exception:
        app.logger.exception("Failed to preload BISINDO model")


if __name__ == "__main__":
    host = os.getenv("HOST", "127.0.0.1")
    port = int(os.getenv("PORT", "5000"))
    app.run(host=host, port=port, debug=False, threaded=True)
