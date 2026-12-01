import axiosClient from './axiosClient';

export const authApi = {
  login: (payload) => axiosClient.post('/auth/login', payload),
  register: (payload) => axiosClient.post('/auth/register', payload),
  logout: (refreshToken) => axiosClient.post('/auth/logout', { refreshToken }),
  forgotPassword: (email) => axiosClient.post('/auth/forgot-password', { email }),
  resetPassword: (payload) => axiosClient.post('/auth/reset-password', payload),
  verifyEmail: (token) => axiosClient.post('/auth/verify-email', { token }),
  resendVerification: (email) => axiosClient.post('/auth/resend-verification', { email }),
};
