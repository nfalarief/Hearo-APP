import React, { useState } from 'react';
import { Icon } from '@iconify/react';
import HearoLogo from './HearoLogo';
import { apiRequest } from '../services/api';

export default function ForgotPasswordFlow({
  initialEmail = '',
  onBackToLogin,
  onNavigateHome,
}) {
  const [step, setStep] = useState('email');
  const [email, setEmail] = useState(initialEmail);
  const [otp, setOtp] = useState('');
  const [password, setPassword] = useState('');
  const [passwordConfirmation, setPasswordConfirmation] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [errorMessage, setErrorMessage] = useState('');
  const [notice, setNotice] = useState('');

  const sendOtp = async (event) => {
    event?.preventDefault();
    setErrorMessage('');
    setNotice('');
    setIsSubmitting(true);

    try {
      const response = await apiRequest('/password/otp', {
        method: 'POST',
        body: { email: email.trim() },
      });
      setNotice(response.message);
      setStep('otp');
    } catch (error) {
      setErrorMessage(error.message);
    } finally {
      setIsSubmitting(false);
    }
  };

  const resetPassword = async (event) => {
    event.preventDefault();
    setErrorMessage('');
    setIsSubmitting(true);

    try {
      const response = await apiRequest('/password/otp/verify', {
        method: 'POST',
        body: {
          email: email.trim(),
          otp,
          password,
          password_confirmation: passwordConfirmation,
        },
      });
      setNotice(response.message);
      setStep('complete');
    } catch (error) {
      setErrorMessage(error.message);
    } finally {
      setIsSubmitting(false);
    }
  };

  return (
    <main className="flex min-h-screen items-center justify-center bg-[#EEF4FF] p-4 sm:p-6">
      <section className="w-full max-w-[480px] overflow-hidden rounded-[28px] border border-white bg-white shadow-[0_24px_70px_-20px_rgba(16,42,67,0.28)]">
        <div className="flex items-center justify-between border-b border-slate-100 px-6 py-5 sm:px-8">
          <button type="button" onClick={onNavigateHome} aria-label="Kembali ke beranda">
            <HearoLogo />
          </button>
          <button
            type="button"
            onClick={() => onBackToLogin?.(email)}
            className="text-xs font-bold text-[#007EDA] hover:underline"
          >
            Ke halaman masuk
          </button>
        </div>

        <div className="px-6 py-8 sm:px-9 sm:py-10">
          <div className="mb-6 flex h-12 w-12 items-center justify-center rounded-2xl bg-[#EEF4FF] text-[#007EDA]">
            <Icon
              icon={step === 'complete' ? 'lucide:shield-check' : 'lucide:lock-keyhole'}
              className="h-6 w-6"
            />
          </div>

          {step === 'email' && (
            <>
              <h1 className="text-2xl font-extrabold tracking-tight text-[#102A43]">
                Lupa kata sandi?
              </h1>
              <p className="mt-2 text-sm leading-relaxed text-slate-500">
                Masukkan email akun Hearo. Kami akan mengirim kode OTP untuk mengatur ulang kata sandi.
              </p>

              <form onSubmit={sendOtp} className="mt-7 space-y-4">
                <div>
                  <label htmlFor="reset-email" className="mb-1.5 block text-xs font-bold text-[#102A43]">
                    Alamat email
                  </label>
                  <div className="relative">
                    <Icon
                      icon="lucide:mail"
                      className="absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-[#007EDA]"
                    />
                    <input
                      id="reset-email"
                      type="email"
                      autoComplete="email"
                      required
                      value={email}
                      onChange={(event) => setEmail(event.target.value)}
                      placeholder="nama@email.com"
                      className="w-full rounded-xl border border-[#DCE7F9] bg-[#F8FAFF] py-3 pl-10 pr-4 text-sm text-[#102A43] outline-none transition focus:border-[#007EDA] focus:bg-white focus:ring-2 focus:ring-[#007EDA]/15"
                    />
                  </div>
                </div>

                {errorMessage && (
                  <p role="alert" className="rounded-xl border border-rose-200 bg-rose-50 px-3.5 py-3 text-xs font-medium text-rose-700">
                    {errorMessage}
                  </p>
                )}

                <button
                  type="submit"
                  disabled={isSubmitting}
                  className="flex w-full items-center justify-center gap-2 rounded-full bg-[#007EDA] py-3.5 text-sm font-bold text-white transition hover:bg-[#0066B2] disabled:cursor-not-allowed disabled:opacity-60"
                >
                  {isSubmitting ? 'Mengirim kode...' : 'Kirim kode OTP'}
                  {!isSubmitting && <Icon icon="lucide:send" className="h-4 w-4" />}
                </button>
              </form>
            </>
          )}

          {step === 'otp' && (
            <>
              <h1 className="text-2xl font-extrabold tracking-tight text-[#102A43]">
                Verifikasi email
              </h1>
              <p className="mt-2 text-sm leading-relaxed text-slate-500">
                Masukkan kode enam digit yang dikirim ke <strong className="text-[#102A43]">{email}</strong>, lalu buat kata sandi baru.
              </p>

              {notice && (
                <p role="status" className="mt-5 rounded-xl border border-sky-100 bg-sky-50 px-3.5 py-3 text-xs leading-relaxed text-sky-800">
                  {notice}
                </p>
              )}

              <form onSubmit={resetPassword} className="mt-5 space-y-4">
                <div>
                  <label htmlFor="reset-otp" className="mb-1.5 block text-xs font-bold text-[#102A43]">
                    Kode OTP
                  </label>
                  <input
                    id="reset-otp"
                    type="text"
                    inputMode="numeric"
                    autoComplete="one-time-code"
                    pattern="[0-9]{6}"
                    maxLength={6}
                    required
                    value={otp}
                    onChange={(event) => setOtp(event.target.value.replace(/\D/g, '').slice(0, 6))}
                    placeholder="000000"
                    className="w-full rounded-xl border border-[#DCE7F9] bg-[#F8FAFF] px-4 py-3 text-center font-mono text-lg font-bold tracking-[0.5em] text-[#102A43] outline-none transition focus:border-[#007EDA] focus:bg-white focus:ring-2 focus:ring-[#007EDA]/15"
                  />
                </div>

                <div>
                  <label htmlFor="reset-password" className="mb-1.5 block text-xs font-bold text-[#102A43]">
                    Kata sandi baru
                  </label>
                  <input
                    id="reset-password"
                    type="password"
                    autoComplete="new-password"
                    minLength={8}
                    maxLength={50}
                    required
                    value={password}
                    onChange={(event) => setPassword(event.target.value)}
                    placeholder="Minimal 8 karakter"
                    className="w-full rounded-xl border border-[#DCE7F9] bg-[#F8FAFF] px-4 py-3 text-sm text-[#102A43] outline-none transition focus:border-[#007EDA] focus:bg-white focus:ring-2 focus:ring-[#007EDA]/15"
                  />
                </div>

                <div>
                  <label htmlFor="reset-password-confirmation" className="mb-1.5 block text-xs font-bold text-[#102A43]">
                    Ulangi kata sandi baru
                  </label>
                  <input
                    id="reset-password-confirmation"
                    type="password"
                    autoComplete="new-password"
                    minLength={8}
                    maxLength={50}
                    required
                    value={passwordConfirmation}
                    onChange={(event) => setPasswordConfirmation(event.target.value)}
                    placeholder="Ketik ulang kata sandi"
                    className="w-full rounded-xl border border-[#DCE7F9] bg-[#F8FAFF] px-4 py-3 text-sm text-[#102A43] outline-none transition focus:border-[#007EDA] focus:bg-white focus:ring-2 focus:ring-[#007EDA]/15"
                  />
                </div>

                {errorMessage && (
                  <p role="alert" className="rounded-xl border border-rose-200 bg-rose-50 px-3.5 py-3 text-xs font-medium text-rose-700">
                    {errorMessage}
                  </p>
                )}

                <button
                  type="submit"
                  disabled={isSubmitting || otp.length !== 6}
                  className="flex w-full items-center justify-center gap-2 rounded-full bg-[#007EDA] py-3.5 text-sm font-bold text-white transition hover:bg-[#0066B2] disabled:cursor-not-allowed disabled:opacity-60"
                >
                  {isSubmitting ? 'Menyimpan...' : 'Ubah kata sandi'}
                  {!isSubmitting && <Icon icon="lucide:check" className="h-4 w-4" />}
                </button>
              </form>

              <div className="mt-5 flex items-center justify-between text-xs">
                <button
                  type="button"
                  onClick={() => {
                    setStep('email');
                    setOtp('');
                    setErrorMessage('');
                    setNotice('');
                  }}
                  className="font-semibold text-slate-500 hover:text-[#102A43]"
                >
                  Ganti email
                </button>
                <button
                  type="button"
                  disabled={isSubmitting}
                  onClick={() => sendOtp()}
                  className="font-bold text-[#007EDA] hover:underline disabled:opacity-50"
                >
                  Kirim ulang kode
                </button>
              </div>
            </>
          )}

          {step === 'complete' && (
            <div className="text-center">
              <h1 className="text-2xl font-extrabold tracking-tight text-[#102A43]">
                Kata sandi diperbarui
              </h1>
              <p role="status" className="mt-2 text-sm leading-relaxed text-slate-500">
                {notice}
              </p>
              <button
                type="button"
                onClick={() => onBackToLogin?.(email)}
                className="mt-7 w-full rounded-full bg-[#007EDA] py-3.5 text-sm font-bold text-white transition hover:bg-[#0066B2]"
              >
                Kembali ke halaman masuk
              </button>
            </div>
          )}

          {step !== 'complete' && (
            <button
              type="button"
              onClick={() => onBackToLogin?.(email)}
              className="mt-7 inline-flex items-center gap-1.5 text-xs font-bold text-slate-500 transition hover:text-[#007EDA]"
            >
              <Icon icon="lucide:arrow-left" className="h-3.5 w-3.5" />
              Kembali ke Log In
            </button>
          )}
        </div>
      </section>
    </main>
  );
}
