import axiosClient from './axiosClient';

export const wishlistApi = {
  list: (signal) => axiosClient.get('/wishlist', { signal }),
  add: (productId) => axiosClient.post(`/wishlist/${productId}`),
  remove: (productId) => axiosClient.delete(`/wishlist/${productId}`),
};
