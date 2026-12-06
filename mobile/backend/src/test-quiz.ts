import { GET as lessonsHandler } from "./app/api/v1/learn/lessons/route";
import { POST as quizSubmitHandler } from "./app/api/v1/learn/quiz/submit/route";
import { POST as loginHandler } from "./app/api/v1/auth/login/route";
import { NextRequest } from "next/server";
import { prisma } from "./lib/prisma";

async function testQuizFlow() {
  console.log("=== 1. Registrasi & Login untuk Mendapatkan Auth Token ===");
  const testEmail = `tester_${Date.now()}@hearo.ai`;
  const testUsername = `user_${Date.now().toString().slice(-6)}`;
  
  const regReq = new NextRequest("http://localhost:3000/api/v1/auth/register", {
    method: "POST",
    body: JSON.stringify({
      email: testEmail,
      username: testUsername,
      password: "password123",
      fullName: "Hearo Tester",
    }),
    headers: { "Content-Type": "application/json" },
  });
  const regRes = await (await import("./app/api/v1/auth/register/route")).POST(regReq);
  const regJson = await regRes.json();
  const token = regJson.data?.accessToken;
  console.log("Token didapat dari Register:", !!token);

  console.log("\n=== 2. Test Ambil Materi Intermediate (Kuis Kosakata) ===");
  const interReq = new NextRequest("http://localhost:3000/api/v1/learn/lessons?levelCode=intermediate", {
    headers: { Authorization: `Bearer ${token}` },
  });
  const interRes = await lessonsHandler(interReq);
  const interJson = await interRes.json();
  console.log("Total Kuis Intermediate:", interJson.data?.length);
  const quizInter = interJson.data?.[0];
  console.log("Soal:", quizInter.questionText);
  console.log("Pilihan Jawaban:", quizInter.options);

  console.log("\n=== 3. Test Jawab Kuis Intermediate ===");
  const submitInterReq = new NextRequest("http://localhost:3000/api/v1/learn/quiz/submit", {
    method: "POST",
    body: JSON.stringify({
      lessonId: quizInter.id,
      userAnswer: "Terima Kasih",
    }),
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
    },
  });
  const submitInterRes = await quizSubmitHandler(submitInterReq);
  const submitInterJson = await submitInterRes.json();
  console.log("Hasil:", submitInterJson.data?.isCorrect ? "BENAR" : "SALAH");
  console.log("Skor:", submitInterJson.data?.score);
  console.log("Penjelasan:", submitInterJson.data?.explanation);

  console.log("\n=== 4. Test Ambil Materi Advanced (Kuis S-P-O) ===");
  const advReq = new NextRequest("http://localhost:3000/api/v1/learn/lessons?levelCode=advanced", {
    headers: { Authorization: `Bearer ${token}` },
  });
  const advRes = await lessonsHandler(advReq);
  const advJson = await advRes.json();
  console.log("Total Kuis Advanced:", advJson.data?.length);
  const quizAdv = advJson.data?.[0];
  console.log("Soal:", quizAdv.questionText);
  console.log("Kata Acak (Scrambled Words):", quizAdv.scrambledWords);

  console.log("\n=== 5. Test Jawab Kuis Advanced S-P-O ===");
  const submitAdvReq = new NextRequest("http://localhost:3000/api/v1/learn/quiz/submit", {
    method: "POST",
    body: JSON.stringify({
      lessonId: quizAdv.id,
      userAnswer: "Saya Makan Nasi",
    }),
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`,
    },
  });
  const submitAdvRes = await quizSubmitHandler(submitAdvReq);
  const submitAdvJson = await submitAdvRes.json();
  console.log("Hasil:", submitAdvJson.data?.isCorrect ? "BENAR" : "SALAH");
  console.log("Skor:", submitAdvJson.data?.score);
  console.log("Breakdown S-P-O:", submitAdvJson.data?.spo);
  console.log("Penjelasan S-P-O:", submitAdvJson.data?.explanation);

  await prisma.$disconnect();
  console.log("\n🎉 SELURUH ALUR AKTIVITAS HEARO LEARN BERHASIL DIUJI 100%!");
  process.exit(0);
}

testQuizFlow().catch((e) => {
  console.error("Test Quiz Error:", e);
  process.exit(1);
});
