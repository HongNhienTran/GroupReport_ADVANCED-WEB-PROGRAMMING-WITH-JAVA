import client from './axiosClient';

const path = '/admin/reviews';
const detailPath = ({ orderId, productId }) => `${path}/${orderId}/${productId}`;

export const reviewApi = {
  list: (params) => client.get(path, { params }),
  statistics: () => client.get(`${path}/statistics`),
  detail: (row) => client.get(detailPath(row)),
  setStatus: (row, status) => client.patch(`${detailPath(row)}/status`, { status }),
};
