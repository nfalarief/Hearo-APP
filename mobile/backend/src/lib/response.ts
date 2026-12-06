import { NextResponse } from "next/server";

export interface ApiResponse<T = unknown> {
  success: boolean;
  message: string;
  data?: T;
  error?: unknown;
}

export const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, X-Requested-With",
};

export function handleCors() {
  return new NextResponse(null, {
    status: 204,
    headers: corsHeaders,
  });
}

export function successResponse<T>(data: T, message = "Success", status = 200) {
  return NextResponse.json<ApiResponse<T>>(
    {
      success: true,
      message,
      data,
    },
    {
      status,
      headers: corsHeaders,
    }
  );
}

export function errorResponse(message = "An error occurred", status = 400, error?: unknown) {
  return NextResponse.json<ApiResponse>(
    {
      success: false,
      message,
      error: error ?? null,
    },
    {
      status,
      headers: corsHeaders,
    }
  );
}

