import client from './axiosClient';

const path = '/admin/flash-sales';
export const flashSaleApi = {
  list: () => client.get(path),
  create: (data) => client.post(path, data),
  update: (id, data) => client.put(`${path}/${id}`, data),
  cancel: (id) => client.delete(`${path}/${id}`),
  reactivate: (id) => client.post(`${path}/${id}/reactivate`),
};
