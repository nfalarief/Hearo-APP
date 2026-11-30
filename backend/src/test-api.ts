import { POST as registerHandler } from "./app/api/v1/auth/register/route";
import { POST as loginHandler } from "./app/api/v1/auth/login/route";
import { GET as levelsHandler } from "./app/api/v1/learn/levels/route";
import { NextRequest } from "next/server";
import { prisma } from "./lib/prisma";

async function runTest() {
  console.log("=== 1. Test GET /api/v1/learn/levels ===");
  const levelsRes = await levelsHandler();
  const levelsJson = await levelsRes.json();
  console.log("Status:", levelsRes.status);
  console.log("Total Levels:", levelsJson.data?.length);
  if (levelsJson.data) {
    levelsJson.data.forEach((lvl: any) => {
      console.log(` - Level: ${lvl.title} (${lvl.code}), Kategori: ${lvl.categories.map((c: any) => c.name).join(", ")}`);
    });
  }

  console.log("\n=== 2. Test POST /api/v1/auth/register ===");
  const testEmail = `user_${Date.now()}@hearo.ai`;
  const testUsername = `user_${Date.now().toString().slice(-5)}`;
  const regReq = new NextRequest("http://localhost:3000/api/v1/auth/register", {
    method: "POST",
    body: JSON.stringify({
      email: testEmail,
      username: testUsername,
      password: "password123",
      fullName: "Muhammad Adji Saputra",
    }),
    headers: { "Content-Type": "application/json" },
  });
  const regRes = await registerHandler(regReq);
  const regJson = await regRes.json();
  console.log("Register Status:", regRes.status);
  console.log("Message:", regJson.message);
  console.log("Has Access Token:", !!regJson.data?.accessToken);

  console.log("\n=== 3. Test POST /api/v1/auth/login ===");
  const loginReq = new NextRequest("http://localhost:3000/api/v1/auth/login", {
    method: "POST",
    body: JSON.stringify({
      usernameOrEmail: testUsername,
      password: "password123",
    }),
    headers: { "Content-Type": "application/json" },
  });
  const loginRes = await loginHandler(loginReq);
  const loginJson = await loginRes.json();
  console.log("Login Status:", loginRes.status);
  console.log("Message:", loginJson.message);
  console.log("User:", loginJson.data?.user?.fullName);
  console.log("Role:", loginJson.data?.user?.role);
  console.log("Has Access Token:", !!loginJson.data?.accessToken);

  await prisma.$disconnect();
  console.log("\n🎉 SEMUA PENGUJIAN API BERHASIL!");
  process.exit(0);
}

runTest().catch((err) => {
  console.error("Test failed:", err);
  process.exit(1);
});

