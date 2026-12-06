import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { generateAccessToken, generateRefreshToken } from "@/lib/jwt";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const loginSchema = z.object({
  usernameOrEmail: z.string().min(1, "Username atau Email wajib diisi"),
  password: z.string().min(1, "Password wajib diisi"),
});

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const validation = loginSchema.safeParse(body);

    if (!validation.success) {
      const issues = validation.error.issues.map((i) => i.message).join(", ");
      return errorResponse(issues, 422);
    }

    const { usernameOrEmail, password } = validation.data;
    const identifier = usernameOrEmail.trim().toLowerCase();

    // Cari user berdasarkan email atau username
    const user = await prisma.user.findFirst({
      where: {
        OR: [{ email: identifier }, { username: identifier }],
      },
      include: {
        profile: true,
      },
    });

    if (!user) {
      return errorResponse("Akun tidak ditemukan. Periksa kembali username/email Anda.", 404);
    }

    if (!user.isActive) {
      return errorResponse("Akun Anda telah dinonaktifkan. Silakan hubungi admin.", 403);
    }

    // Verifikasi password
    const isPasswordValid = await bcrypt.compare(password, user.passwordHash);
    if (!isPasswordValid) {
      return errorResponse("Password yang Anda masukkan salah.", 401);
    }

    // Generate JWT
    const tokenPayload = {
      userId: user.id,
      email: user.email,
      username: user.username,
      role: user.role,
    };

    const accessToken = generateAccessToken(tokenPayload);
    const refreshToken = generateRefreshToken(tokenPayload);

    // Simpan refresh token di DB
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30);

    const refreshTokenSalt = await bcrypt.genSalt(8);
    const tokenHash = await bcrypt.hash(refreshToken, refreshTokenSalt);

    await prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash,
        expiresAt,
      },
    });

    return successResponse(
      {
        user: {
          id: user.id,
          email: user.email,
          username: user.username,
          fullName: user.fullName,
          role: user.role,
          profile: user.profile,
        },
        accessToken,
        refreshToken,
      },
      "Login berhasil! Selamat datang di Hearo AI."
    );
  } catch (error) {
    console.error("Login Error:", error);
    return errorResponse("Terjadi kesalahan pada server saat login.", 500, error);
  }
}

