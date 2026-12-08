import { prisma } from "@/lib/prisma";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

export async function GET() {
  try {
    await prisma.$queryRawUnsafe("SELECT 1");
    return successResponse(
      {
        status: "ok",
        database: "connected",
        timestamp: new Date().toISOString(),
      },
      "Hearo backend healthy."
    );
  } catch (error) {
    console.error("Health Check Error:", error);
    return errorResponse("Database connection failed.", 503, error);
  }
}
