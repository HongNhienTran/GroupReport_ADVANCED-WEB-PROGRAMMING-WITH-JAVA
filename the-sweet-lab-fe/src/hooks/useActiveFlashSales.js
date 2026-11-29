import { useEffect, useState } from 'react';
import axiosClient from '../api/axiosClient';

export function useActiveFlashSales() {
  const [sales, setSales] = useState(null);
  const [error, setError] = useState(false);
  const [attempt, setAttempt] = useState(0);
  const [now, setNow] = useState(Date.now);

  useEffect(() => {
    let request;
    async function load() {
      request?.abort();
      const controller = new AbortController();
      request = controller;
      try {
        const res = await axiosClient.get('/flash-sales/active', { signal: controller.signal });
        if (!controller.signal.aborted) { setSales(res.data); setError(false); setNow(Date.now()); }
      } catch {
        if (!controller.signal.aborted) setError(true);
      }
    }
    function visible() { if (!document.hidden) load(); }
    load();
    const poll = setInterval(visible, 30000);
    const clock = setInterval(() => setNow(Date.now()), 1000);
    document.addEventListener('visibilitychange', visible);
    return () => {
      request?.abort(); clearInterval(poll); clearInterval(clock);
      document.removeEventListener('visibilitychange', visible);
    };
  }, [attempt]);

  const live = error ? [] : (sales || []).filter((s) => Date.parse(s.endsAt) > now);
  function retry() { setError(false); setSales(null); setAttempt((n) => n + 1); }
  return { sales, error, live, now, retry };
}
