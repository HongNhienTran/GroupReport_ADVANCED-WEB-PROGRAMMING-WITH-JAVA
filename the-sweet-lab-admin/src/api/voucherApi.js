import client from './axiosClient';

const path = '/admin/vouchers';
export const voucherApi = {
  list: () => client.get(path),
  create: (data) => client.post(path, data),
  update: (id, data) => client.put(`${path}/${id}`, data),
  setEnabled: (id, enabled) => client.patch(`${path}/${id}/status`, null, { params: { enabled } }),
  disable: (id) => client.delete(`${path}/${id}`),
};
