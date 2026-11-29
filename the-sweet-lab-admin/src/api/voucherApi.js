import client from './axiosClient';

const path = '/admin/vouchers';
export const voucherApi = {
  list: () => client.get(path),
  create: (data) => client.post(path, data),
  update: (id, data) => client.put(`${path}/${id}`, data),
  disable: (id) => client.delete(`${path}/${id}`),
};
