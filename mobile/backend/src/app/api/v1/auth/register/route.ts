import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { generateAccessToken, generateRefreshToken } from "@/lib/jwt";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const registerSchema = z.object({
  email: z.string().email("Format email tidak valid"),
  username: z
    .string()
    .min(3, "Username minimal 3 karakter")
    .max(30, "Username maksimal 30 karakter")
    .regex(/^[a-zA-Z0-9_]+$/, "Username hanya boleh berisi huruf, angka, dan underscore"),
  password: z.string().min(6, "Password minimal 6 karakter"),
  fullName: z.string().min(2, "Nama lengkap minimal 2 karakter").optional(),
});

export async function POST(req: NextRequest) {
  try {
    const body = await req.json();
    const validation = registerSchema.safeParse(body);

    if (!validation.success) {
      const issues = validation.error.issues.map((i) => i.message).join(", ");
      return errorResponse(issues, 422, validation.error.format());
    }

    const { email, username, password, fullName } = validation.data;

    // Cek apakah email atau username sudah dipakai
    const existingUser = await prisma.user.findFirst({
      where: {
        OR: [{ email: email.toLowerCase() }, { username: username.toLowerCase() }],
      },
    });

    if (existingUser) {
      if (existingUser.email === email.toLowerCase()) {
        return errorResponse("Email sudah terdaftar. Silakan gunakan email lain.", 409);
      }
      return errorResponse("Username sudah digunakan. Silakan pilih username lain.", 409);
    }

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const passwordHash = await bcrypt.hash(password, salt);

    // Buat user dan profil awal secara transaksi
    const user = await prisma.user.create({
      data: {
        email: email.toLowerCase(),
        username: username.toLowerCase(),
        passwordHash,
        fullName: fullName || username,
        profile: {
          create: {
            hearingStatus: "DEAF",
            bio: "Pengguna Hearo AI",
          },
        },
      },
      include: {
        profile: true,
      },
    });

    // Generate JWT Tokens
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
      "Registrasi akun Hearo AI berhasil!",
      201
    );
  } catch (error) {
    console.error("Register Error:", error);
    return errorResponse("Terjadi kesalahan pada server saat registrasi.", 500, error);
  }
}

