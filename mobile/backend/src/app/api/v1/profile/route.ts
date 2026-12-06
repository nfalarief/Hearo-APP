import { NextRequest } from "next/server";
import { prisma } from "@/lib/prisma";
import { requireAuth } from "@/lib/auth-middleware";
import bcrypt from "bcryptjs";
import { z } from "zod";
import { successResponse, errorResponse, handleCors } from "@/lib/response";

export async function OPTIONS() {
  return handleCors();
}

const updateProfileSchema = z.object({
  fullName: z.string().min(2, "Nama minimal 2 karakter").optional(),
  email: z.string().email("Format email tidak valid").optional(),
  avatarUrl: z.string().url("URL avatar tidak valid").optional().nullable(),
  bio: z.string().max(300, "Bio maksimal 300 karakter").optional().nullable(),
  hearingStatus: z.enum(["DEAF", "HARD_OF_HEARING", "HEARING"]).optional(),
  currentPassword: z.string().min(1, "Kata sandi saat ini wajib diisi").optional(),
  newPassword: z.string().min(6, "Kata sandi baru minimal 6 karakter").optional(),
});

export async function PUT(req: NextRequest) {
  const auth = requireAuth(req);
  if ("errorResponse" in auth) {
    return auth.errorResponse;
  }

  try {
    const body = await req.json();
    const validation = updateProfileSchema.safeParse(body);

    if (!validation.success) {
      const issues = validation.error.issues.map((i) => i.message).join(", ");
      return errorResponse(issues, 422);
    }

    const { fullName, email, avatarUrl, bio, hearingStatus, currentPassword, newPassword } =
      validation.data;

    let newPasswordHash: string | undefined;
    if (newPassword) {
      if (!currentPassword) {
        return errorResponse("Kata sandi saat ini wajib diisi untuk mengubah kata sandi.", 422);
      }
      const existingUser = await prisma.user.findUnique({
        where: { id: auth.user.userId },
      });
      if (!existingUser) {
        return errorResponse("Pengguna tidak ditemukan.", 404);
      }
      const isCurrentValid = await bcrypt.compare(currentPassword, existingUser.passwordHash);
      if (!isCurrentValid) {
        return errorResponse("Kata sandi saat ini salah.", 401);
      }
      const salt = await bcrypt.genSalt(10);
      newPasswordHash = await bcrypt.hash(newPassword, salt);
    }

    // Cek jika email diganti apakah sudah dipakai oleh user lain
    if (email) {
      const existingEmail = await prisma.user.findFirst({
        where: {
          email: email.toLowerCase(),
          NOT: { id: auth.user.userId },
        },
      });
      if (existingEmail) {
        return errorResponse("Email sudah digunakan oleh akun lain.", 409);
      }
    }

    // Update User & Profile
    const updatedUser = await prisma.user.update({
      where: { id: auth.user.userId },
      data: {
        ...(fullName ? { fullName } : {}),
        ...(email ? { email: email.toLowerCase() } : {}),
        ...(newPasswordHash ? { passwordHash: newPasswordHash } : {}),
        profile: {
          upsert: {
            create: {
              ...(avatarUrl !== undefined ? { avatarUrl } : {}),
              ...(bio !== undefined ? { bio } : {}),
              ...(hearingStatus ? { hearingStatus } : {}),
            },
            update: {
              ...(avatarUrl !== undefined ? { avatarUrl } : {}),
              ...(bio !== undefined ? { bio } : {}),
              ...(hearingStatus ? { hearingStatus } : {}),
            },
          },
        },
      },
      include: {
        profile: true,
      },
    });

    return successResponse(
      {
        id: updatedUser.id,
        email: updatedUser.email,
        username: updatedUser.username,
        fullName: updatedUser.fullName,
        profile: updatedUser.profile,
      },
      "Profil berhasil diperbarui!"
    );
  } catch (error) {
    console.error("Update Profile Error:", error);
    return errorResponse("Gagal memperbarui profil pengguna.", 500, error);
  }
}

