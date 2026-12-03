const video = document.getElementById("sourceVideo");
const preview = document.getElementById("previewCanvas");
const previewContext = preview.getContext("2d");
const startButton = document.getElementById("startButton");
const stopButton = document.getElementById("stopButton");
const cameraState = document.getElementById("cameraState");
const previewWrap = document.getElementById("previewWrap");
const gestureLabel = document.getElementById("gestureLabel");
const gestureCaption = document.getElementById("gestureCaption");
const confidenceValue = document.getElementById("confidenceValue");
const confidenceBar = document.getElementById("confidenceBar");
const gestureHint = document.getElementById("gestureHint");
const objectList = document.getElementById("objectList");
const objectCount = document.getElementById("objectCount");
const statusText = document.getElementById("statusText");
const statusLed = document.getElementById("statusLed");
const modelText = document.getElementById("modelText");
const modelLed = document.getElementById("modelLed");
const compositionOutput = document.getElementById("compositionOutput");
const compositionHint = document.getElementById("compositionHint");
const composerStatus = document.getElementById("composerStatus");
const topbar = document.querySelector(".topbar");

const capture = document.createElement("canvas");
const captureContext = capture.getContext("2d", { willReadFrequently: true });
let stream = null;
let active = false;
let rendering = false;
let detections = [];
let currentFrameSize = { width: 0, height: 0 };
let lastDetectionAt = 0;
let lastScrollY = window.scrollY;
let compositionWindow = [];
let committedLetter = null;
let noGestureSince = null;

const COMPOSE_CONFIDENCE = 0.65;
const COMPOSE_WINDOW_SIZE = 5;
const COMPOSE_REQUIRED_VOTES = 4;
const REPEAT_LETTER_RELEASE_MS = 650;

window.addEventListener("scroll", () => {
  const currentScrollY = window.scrollY;
  if (currentScrollY < 80 || currentScrollY < lastScrollY - 6) {
    topbar.classList.remove("topbar-hidden");
  } else if (currentScrollY > lastScrollY + 6) {
    topbar.classList.add("topbar-hidden");
  }
  lastScrollY = currentScrollY;
}, { passive: true });

function setCameraState(label, isActive) {
  cameraState.querySelector("span").textContent = label;
  cameraState.classList.toggle("active", isActive);
}

function updateResults(items) {
  detections = items || [];
  const gestures = detections.filter((item) => item.kind === "bisindo").sort((a, b) => b.confidence - a.confidence);
  const bestGesture = gestures[0];
  updateComposition(bestGesture);

  if (bestGesture) {
    gestureLabel.textContent = bestGesture.label;
    gestureCaption.textContent = "Isyarat BISINDO";
    const percent = Math.round(bestGesture.confidence * 100);
    confidenceValue.innerHTML = `${percent}<small>%</small>`;
    confidenceBar.style.width = `${percent}%`;
    gestureHint.textContent = "Hasil diperbarui langsung dari frame kamera.";
  } else {
    gestureLabel.textContent = "—";
    gestureCaption.textContent = active ? "Arahkan tangan ke kamera" : "Menunggu isyarat";
    confidenceValue.innerHTML = "—<small>%</small>";
    confidenceBar.style.width = "0%";
    gestureHint.textContent = active ? "Belum ada isyarat BISINDO yang terdeteksi." : "Mulai kamera untuk melihat hasil deteksi.";
  }

  const objects = detections.filter((item) => item.kind === "object").sort((a, b) => b.confidence - a.confidence);
  const uniqueObjects = [];
  const seen = new Set();
  for (const item of objects) {
    if (seen.has(item.label)) continue;
    seen.add(item.label);
    uniqueObjects.push(item);
  }
  objectCount.textContent = String(uniqueObjects.length);
  if (!uniqueObjects.length) {
    objectList.innerHTML = '<div class="empty-object">Belum ada objek terdeteksi</div>';
  } else {
    objectList.innerHTML = uniqueObjects.slice(0, 5).map((item) => `
      <div class="object-item"><span>${escapeHtml(item.label)}</span><small>${Math.round(item.confidence * 100)}%</small></div>
    `).join("");
  }
}

function updateComposition(gesture) {
  const now = performance.now();
  const detectedLetter = gesture && /^[A-Z]$/.test(gesture.label) ? gesture.label : null;

  if (!detectedLetter) {
    compositionWindow = [];
    if (noGestureSince === null) noGestureSince = now;
    if (now - noGestureSince >= REPEAT_LETTER_RELEASE_MS) committedLetter = null;

    composerStatus.textContent = active ? "Menunggu isyarat" : "Siap";
    composerStatus.classList.remove("is-listening", "is-added");
    compositionHint.textContent = active
      ? "Tunjukkan satu huruf dengan jelas. Prediksi dengan confidence rendah tidak dimasukkan."
      : "Mulai kamera. Tahan isyarat sampai huruf stabil agar ditambahkan.";
    return;
  }

  noGestureSince = null;
  if (gesture.confidence < COMPOSE_CONFIDENCE) {
    compositionWindow = [];
    composerStatus.textContent = "Belum yakin";
    composerStatus.classList.remove("is-listening", "is-added");
    compositionHint.textContent = "Isyarat terdeteksi, tetapi confidence belum cukup untuk dimasukkan.";
    return;
  }

  const label = detectedLetter;
  compositionWindow.push(label);
  if (compositionWindow.length > COMPOSE_WINDOW_SIZE) compositionWindow.shift();

  const votes = new Map();
  for (const candidate of compositionWindow) votes.set(candidate, (votes.get(candidate) || 0) + 1);
  const stable = [...votes.entries()].sort((a, b) => b[1] - a[1])[0];

  composerStatus.classList.remove("is-added");
  composerStatus.classList.add("is-listening");
  if (compositionWindow.length < COMPOSE_WINDOW_SIZE || stable[1] < COMPOSE_REQUIRED_VOTES) {
    composerStatus.textContent = "Membaca…";
    compositionHint.textContent = "Menunggu huruf yang sama terdeteksi stabil.";
    return;
  }

  const stableLetter = stable[0];
  if (stableLetter !== committedLetter) {
    compositionOutput.value += stableLetter;
    compositionOutput.scrollTop = compositionOutput.scrollHeight;
    committedLetter = stableLetter;
    composerStatus.textContent = `${stableLetter} ditambahkan`;
    composerStatus.classList.remove("is-listening");
    composerStatus.classList.add("is-added");
    compositionHint.textContent = "Huruf masuk satu kali. Untuk huruf yang sama lagi, lepaskan tangan sebentar lalu bentuk ulang.";
  } else {
    composerStatus.textContent = `${stableLetter} sudah masuk`;
    compositionHint.textContent = "Ubah isyarat untuk menambahkan huruf berikutnya, atau lepaskan tangan sebentar untuk mengulang huruf ini.";
  }
}

function resetCompositionTracking() {
  compositionWindow = [];
  committedLetter = null;
  noGestureSince = null;
}

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (character) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
  })[character]);
}

function drawPreview() {
  if (!active || video.readyState < HTMLMediaElement.HAVE_CURRENT_DATA) {
    rendering = false;
    return;
  }
  rendering = true;
  const width = preview.width;
  const height = preview.height;
  if (!width || !height) {
    requestAnimationFrame(drawPreview);
    return;
  }

  previewContext.clearRect(0, 0, width, height);
  previewContext.save();
  previewContext.translate(width, 0);
  previewContext.scale(-1, 1);
  previewContext.drawImage(video, 0, 0, width, height);
  previewContext.restore();

  const scaleX = width / Math.max(currentFrameSize.width, 1);
  const scaleY = height / Math.max(currentFrameSize.height, 1);
  for (const item of detections) {
    const [rawX1, y1, rawX2, y2] = item.box;
    const x1 = width - rawX2 * scaleX;
    const x2 = width - rawX1 * scaleX;
    const top = y1 * scaleY;
    const bottom = y2 * scaleY;
    const color = item.kind === "bisindo" ? "#4380ff" : "#20bd91";
    const label = `${item.kind === "bisindo" ? "BISINDO" : "Objek"}: ${item.label} ${Math.round(item.confidence * 100)}%`;

    previewContext.strokeStyle = color;
    previewContext.lineWidth = Math.max(2, width / 550);
    previewContext.strokeRect(x1, top, x2 - x1, bottom - top);
    previewContext.font = `600 ${Math.max(12, width / 70)}px "DM Sans", sans-serif`;
    const textWidth = previewContext.measureText(label).width;
    const labelTop = Math.max(0, top - 27);
    previewContext.fillStyle = color;
    previewContext.fillRect(x1, labelTop, textWidth + 14, 24);
    previewContext.fillStyle = "#ffffff";
    previewContext.fillText(label, x1 + 7, labelTop + 17);
  }

  requestAnimationFrame(drawPreview);
}

function wait(milliseconds) {
  return new Promise((resolve) => window.setTimeout(resolve, milliseconds));
}

async function detectLoop() {
  while (active) {
    if (video.readyState >= HTMLMediaElement.HAVE_CURRENT_DATA && !document.hidden) {
      const sourceWidth = video.videoWidth;
      const sourceHeight = video.videoHeight;
      const scale = Math.min(640 / sourceWidth, 480 / sourceHeight, 1);
      capture.width = Math.max(1, Math.round(sourceWidth * scale));
      capture.height = Math.max(1, Math.round(sourceHeight * scale));
      currentFrameSize = { width: capture.width, height: capture.height };
      captureContext.drawImage(video, 0, 0, capture.width, capture.height);

      const blob = await new Promise((resolve) => capture.toBlob(resolve, "image/jpeg", 0.78));
      if (blob && active) {
        const form = new FormData();
        form.append("frame", blob, "frame.jpg");
        try {
          const response = await fetch("/api/detect", { method: "POST", body: form });
          const data = await response.json();
          if (!response.ok) throw new Error(data.error || "Deteksi gagal.");
          currentFrameSize = { width: data.width, height: data.height };
          updateResults(data.detections);
          const now = performance.now();
          if (lastDetectionAt) {
            const fps = 1000 / (now - lastDetectionAt);
            document.getElementById("previewHint").textContent = `Inference lokal · ${fps.toFixed(1)} FPS`;
          }
          lastDetectionAt = now;
        } catch (error) {
          gestureHint.textContent = error.message;
          statusText.textContent = "Inference gagal";
        }
      }
    }
    await wait(70);
  }
}

async function startCamera() {
  if (active) return;
  if (!navigator.mediaDevices?.getUserMedia) {
    statusText.textContent = "Buka aplikasi lewat http://127.0.0.1:5000";
    return;
  }
  startButton.disabled = true;
  statusText.textContent = "Meminta izin kamera…";
  setCameraState("Menghubungkan…", false);
  try {
    stream = await navigator.mediaDevices.getUserMedia({
      audio: false,
      video: { width: { ideal: 1280 }, height: { ideal: 720 }, facingMode: "user" },
    });
    video.srcObject = stream;
    await video.play();
    preview.width = video.videoWidth;
    preview.height = video.videoHeight;
    active = true;
    resetCompositionTracking();
    previewWrap.classList.add("running");
    startButton.disabled = true;
    stopButton.disabled = false;
    statusText.textContent = "Kamera aktif";
    statusLed.classList.add("ready");
    setCameraState("Aktif", true);
    if (!rendering) requestAnimationFrame(drawPreview);
    detectLoop();
  } catch (error) {
    startButton.disabled = false;
    statusLed.classList.add("error");
    setCameraState("Tidak dapat diakses", false);
    statusText.textContent = error.name === "NotAllowedError" ? "Izin kamera ditolak" : "Kamera tidak tersedia";
    gestureHint.textContent = "Izinkan akses kamera di browser, lalu coba lagi.";
  }
}

function stopCamera() {
  active = false;
  resetCompositionTracking();
  if (stream) {
    stream.getTracks().forEach((track) => track.stop());
    stream = null;
  }
  video.srcObject = null;
  previewWrap.classList.remove("running");
  previewContext.clearRect(0, 0, preview.width, preview.height);
  detections = [];
  updateResults([]);
  startButton.disabled = false;
  stopButton.disabled = true;
  statusText.textContent = "Kamera berhenti";
  statusLed.classList.remove("ready", "error");
  setCameraState("Belum aktif", false);
}

async function loadStatus() {
  try {
    const response = await fetch("/api/status");
    const data = await response.json();
    if (data.bisindo_ready && data.objects_ready) {
      modelText.textContent = `BISINDO + objek · ${data.device}`;
      modelLed.classList.add("ready");
    } else {
      modelText.textContent = data.bisindo_ready ? "Model objek akan dimuat saat mulai" : "Jalankan training BISINDO dulu";
      modelLed.classList.toggle("error", !data.bisindo_ready);
    }
  } catch {
    modelText.textContent = "Backend tidak terhubung";
    modelLed.classList.add("error");
  }
}

startButton.addEventListener("click", startCamera);
stopButton.addEventListener("click", stopCamera);
window.addEventListener("beforeunload", () => {
  if (stream) stream.getTracks().forEach((track) => track.stop());
});
loadStatus();
