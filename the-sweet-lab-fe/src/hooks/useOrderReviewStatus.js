import { useCallback, useEffect, useState } from 'react';
import { reviewApi, reviewError } from '../api/reviewApi';

// Share only in-flight reads. Each new visit reads the customer's current purchases.
const pending = new Map();
const changed = 'sweetlab:review-created';

function purchases(accountId, productId) {
  const key = JSON.stringify([accountId, productId]);
  if (!pending.has(key)) {
    const request = reviewApi.purchases(productId).finally(() => {
      if (pending.get(key) === request) pending.delete(key);
    });
    pending.set(key, request);
  }
  return pending.get(key);
}

export function notifyReviewCreated(accountId, productId, orderId) {
  pending.delete(JSON.stringify([accountId, productId]));
  window.dispatchEvent(new CustomEvent(changed, { detail: { accountId, productId, orderId } }));
}

export function useOrderReviewStatus(accountId, productId) {
  const [rows, setRows] = useState(null);
  const [error, setError] = useState('');
  const [revision, setRevision] = useState(0);
  const reload = useCallback(() => setRevision((value) => value + 1), []);
  useEffect(() => {
    if (accountId == null || productId == null) return;
    let active = true;
    const newlyReviewed = new Set();
    function onCreated({ detail }) {
      if (detail.accountId !== accountId || detail.productId !== productId) return;
      newlyReviewed.add(detail.orderId);
      setRows((previous) => previous?.map((row) => row.orderId === detail.orderId ? { ...row, reviewed: true } : row) ?? null);
    }
    setRows(null);
    setError('');
    window.addEventListener(changed, onCreated);
    purchases(accountId, productId).then(({ data }) => {
      if (active) setRows(data.map((row) => newlyReviewed.has(row.orderId) ? { ...row, reviewed: true } : row));
    }).catch((err) => { if (active) setError(reviewError(err)); });
    return () => {
      active = false;
      window.removeEventListener(changed, onCreated);
    };
  }, [accountId, productId, revision]);
  return { rows, error, reload };
}
