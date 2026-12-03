const Recognition = window.SpeechRecognition || window.webkitSpeechRecognition;
const sttLanguage = document.getElementById("sttLanguage");
const sttStatus = document.getElementById("sttStatus");
const speechOutput = document.getElementById("speechOutput");
const voiceOrb = document.getElementById("voiceOrb");
const pauseRecording = document.getElementById("pauseRecording");
const clearTranscript = document.getElementById("clearTranscript");

let recognition = null;
let manuallyStopped = false;
let recognitionActive = false;
let recognitionStarted = false;
let pendingStop = false;
let recognitionPaused = false;
let sessionTranscriptBase = "";
let sessionResultOffset = 0;
let sessionLastResultCount = 0;

function setRecognitionStatus(message, state = "") {
  sttStatus.lastElementChild.textContent = message;
  sttStatus.classList.remove("is-listening", "is-error");
  if (state) sttStatus.classList.add(state);
}

function setVoiceOrbActive(active) {
  voiceOrb.classList.toggle("is-listening", active);
  voiceOrb.setAttribute("aria-pressed", String(active));
  const label = active ? "Hentikan perekaman" : "Mulai merekam";
  voiceOrb.setAttribute("aria-label", label);
  voiceOrb.title = label;
  pauseRecording.hidden = !active && !recognitionPaused;
  pauseRecording.classList.toggle("is-paused", recognitionPaused);
  pauseRecording.setAttribute("aria-label", recognitionPaused ? "Lanjutkan rekaman" : "Jeda rekaman");
  pauseRecording.title = recognitionPaused ? "Lanjutkan rekaman" : "Jeda rekaman";
}

function startRecognition() {
  if (!recognition || recognitionActive) return;
  recognition.lang = sttLanguage.value;
  recognitionActive = true;
  recognitionStarted = false;
  pendingStop = false;
  recognitionPaused = false;
  sessionTranscriptBase = speechOutput.value.trim();
  sessionResultOffset = 0;
  sessionLastResultCount = 0;
  setVoiceOrbActive(false);
  manuallyStopped = false;
  setRecognitionStatus("Mengaktifkan mikrofon…");
  try {
    recognition.start();
  } catch (error) {
    recognitionActive = false;
    setVoiceOrbActive(false);
    setRecognitionStatus(error.name === "InvalidStateError" ? "Pengenalan suara sedang aktif." : "Mikrofon belum dapat dimulai.", "is-error");
  }
}

function stopRecognition() {
  if (!recognition || !recognitionActive) return;
  manuallyStopped = true;
  pendingStop = true;
  setRecognitionStatus("Menghentikan perekaman…", "is-listening");
  if (recognitionStarted) {
    pendingStop = false;
    try {
      recognition.stop();
    } catch {
      // onend will restore the idle state if the browser already stopped recognition.
    }
  }
}

function togglePauseRecognition() {
  if (recognitionPaused) {
    recognitionPaused = false;
    setVoiceOrbActive(false);
    startRecognition();
    return;
  }
  if (!recognitionActive || !recognitionStarted) return;
  recognitionPaused = true;
  manuallyStopped = false;
  setVoiceOrbActive(false);
  setRecognitionStatus("Rekaman dijeda.");
  recognition.stop();
}

if (!Recognition) {
  voiceOrb.disabled = true;
  pauseRecording.disabled = true;
  voiceOrb.setAttribute("aria-label", "Pengenalan suara tidak didukung browser ini");
  setRecognitionStatus("Pengenalan suara tidak didukung browser ini.", "is-error");
} else {
  recognition = new Recognition();
  recognition.continuous = true;
  recognition.interimResults = true;
  recognition.maxAlternatives = 1;
  recognition.lang = sttLanguage.value;

  recognition.onstart = () => {
    recognitionStarted = true;
    recognitionActive = true;
    setVoiceOrbActive(true);
    setRecognitionStatus("Mendengarkan…", "is-listening");
    if (pendingStop) {
      pendingStop = false;
      recognition.stop();
    }
  };

  recognition.onresult = (event) => {
    let recognizedText = "";
    sessionLastResultCount = event.results.length;
    for (let i = sessionResultOffset; i < event.results.length; i += 1) {
      recognizedText += event.results[i][0].transcript;
    }
    const base = sessionTranscriptBase;
    const spoken = recognizedText.trim();
    speechOutput.value = base && spoken ? `${base} ${spoken}` : base || spoken;
    speechOutput.scrollTop = speechOutput.scrollHeight;
  };

  recognition.onerror = (event) => {
    const messages = {
      "not-allowed": "Izin mikrofon ditolak. Izinkan mikrofon di browser.",
      "service-not-allowed": "Layanan pengenalan suara tidak diizinkan browser.",
      "no-speech": "Tidak ada suara yang terdengar. Coba bicara lebih dekat ke mikrofon.",
      "audio-capture": "Mikrofon tidak ditemukan atau sedang digunakan aplikasi lain.",
      network: "Layanan pengenalan suara membutuhkan koneksi internet.",
    };
    setRecognitionStatus(messages[event.error] || `Pengenalan suara gagal: ${event.error}.`, "is-error");
  };

  recognition.onend = () => {
    recognitionActive = false;
    recognitionStarted = false;
    pendingStop = false;
    if (recognitionPaused) {
      setVoiceOrbActive(false);
      return;
    }
    setVoiceOrbActive(false);
    if (manuallyStopped) setRecognitionStatus("Perekaman dihentikan.");
    else if (!sttStatus.classList.contains("is-error")) setRecognitionStatus("Siap menggunakan mikrofon.");
  };

  voiceOrb.addEventListener("click", () => {
    if (recognitionPaused) {
      recognitionPaused = false;
      setVoiceOrbActive(false);
      manuallyStopped = true;
      setRecognitionStatus("Perekaman dihentikan.");
    } else if (recognitionActive) stopRecognition();
    else startRecognition();
  });

  pauseRecording.addEventListener("click", togglePauseRecognition);

  sttLanguage.addEventListener("change", () => {
    if (recognitionActive) stopRecognition();
    else if (recognitionPaused) {
      recognitionPaused = false;
      setVoiceOrbActive(false);
      setRecognitionStatus("Siap menggunakan mikrofon.");
    }
  });
}

clearTranscript.addEventListener("click", () => {
  speechOutput.value = "";
  sessionTranscriptBase = "";
  if (recognitionActive) sessionResultOffset = sessionLastResultCount;
  if (Recognition) setRecognitionStatus("Teks transkripsi dihapus.");
});

const ttsLanguage = document.getElementById("ttsLanguage");
const ttsVoice = document.getElementById("ttsVoice");
const ttsInput = document.getElementById("ttsInput");
const speakText = document.getElementById("speakText");
const pauseSpeech = document.getElementById("pauseSpeech");
const stopSpeech = document.getElementById("stopSpeech");
const ttsStatus = document.getElementById("ttsStatus");
const synthesis = window.speechSynthesis;
let availableVoices = [];

function loadVoices() {
  if (!synthesis) return;
  availableVoices = synthesis.getVoices();
  const preferredVoice = ttsVoice.value;
  ttsVoice.replaceChildren(new Option("Suara bawaan perangkat", ""));
  availableVoices.forEach((voice, index) => {
    ttsVoice.add(new Option(`${voice.name} (${voice.lang})`, String(index)));
  });
  if (preferredVoice && Number(preferredVoice) < availableVoices.length) ttsVoice.value = preferredVoice;
  if (!preferredVoice) {
    const indonesianVoice = availableVoices.findIndex((voice) => voice.lang.toLowerCase().startsWith("id"));
    if (indonesianVoice >= 0) ttsVoice.value = String(indonesianVoice);
  }
}

if (!synthesis) {
  speakText.disabled = true;
  pauseSpeech.disabled = true;
  ttsStatus.textContent = "Text-to-speech tidak didukung browser ini.";
} else {
  loadVoices();
  synthesis.addEventListener("voiceschanged", loadVoices);

  speakText.addEventListener("click", () => {
    const text = ttsInput.value.trim();
    if (!text) {
      ttsStatus.textContent = "Masukkan teks yang ingin dibacakan.";
      ttsInput.focus();
      return;
    }
    synthesis.cancel();
    const utterance = new SpeechSynthesisUtterance(text);
    utterance.lang = ttsLanguage.value;
    const chosenVoice = ttsVoice.value;
    if (chosenVoice !== "" && availableVoices[Number(chosenVoice)]) utterance.voice = availableVoices[Number(chosenVoice)];
    utterance.onstart = () => {
      ttsStatus.textContent = "Sedang membacakan teks…";
      pauseSpeech.disabled = false;
      pauseSpeech.textContent = "Jeda";
    };
    utterance.onend = () => {
      ttsStatus.textContent = "Selesai membacakan teks.";
      pauseSpeech.disabled = true;
      pauseSpeech.textContent = "Jeda";
    };
    utterance.onerror = () => {
      ttsStatus.textContent = "Suara tidak dapat diputar. Coba pilih suara lain.";
      pauseSpeech.disabled = true;
    };
    synthesis.speak(utterance);
  });

  pauseSpeech.addEventListener("click", () => {
    if (synthesis.paused) {
      synthesis.resume();
      pauseSpeech.textContent = "Jeda";
      ttsStatus.textContent = "Melanjutkan pembacaan…";
    } else if (synthesis.speaking) {
      synthesis.pause();
      pauseSpeech.textContent = "Lanjutkan";
      ttsStatus.textContent = "Pembacaan dijeda.";
    }
  });

  stopSpeech.addEventListener("click", () => {
    synthesis.cancel();
    pauseSpeech.disabled = true;
    pauseSpeech.textContent = "Jeda";
    ttsStatus.textContent = "Pembacaan dihentikan.";
  });

  ttsLanguage.addEventListener("change", () => {
    const langPrefix = ttsLanguage.value.split("-")[0].toLowerCase();
    const firstMatchingVoice = availableVoices.findIndex((voice) => voice.lang.toLowerCase().startsWith(langPrefix));
    if (firstMatchingVoice >= 0) ttsVoice.value = String(firstMatchingVoice);
    else ttsVoice.value = "";
  });
}
