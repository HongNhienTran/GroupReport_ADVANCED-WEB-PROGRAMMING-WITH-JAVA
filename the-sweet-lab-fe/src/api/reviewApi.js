import axiosClient from './axiosClient';

export const reviewApi = {
  purchases: (productId) => axiosClient.get('/reviews/purchases', { params: { productId } }),
  create: (productId, review) => axiosClient.post(`/products/${productId}/reviews`, review),
};

export function reviewError(error) {
  const body = error.response?.data;
  return Object.values(body?.errors ?? {}).join('. ') || body?.message || 'Không kết nối được máy chủ. Vui lòng thử lại.';
}
