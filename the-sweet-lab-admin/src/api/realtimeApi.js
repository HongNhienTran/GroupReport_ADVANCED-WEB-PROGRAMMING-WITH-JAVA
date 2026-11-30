const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:8080/api/v1';

export function subscribeAdminOrderEvents(onOrderEvent) {
  const controller = new AbortController();
  let stopped = false;
  let retryTimer = null;

  async function connect() {
    if (stopped) return;
    const token = localStorage.getItem('adminAccessToken');
    if (!token) return;

    try {
      const response = await fetch(`${API_BASE_URL}/admin/realtime/orders`, {
        method: 'GET',
        headers: {
          Authorization: `Bearer ${token}`,
          Accept: 'text/event-stream',
        },
        signal: controller.signal,
      });

      if (!response.ok || !response.body) {
        throw new Error(`SSE status ${response.status}`);
      }

      const reader = response.body.getReader();
      const decoder = new TextDecoder('utf-8');
      let buffer = '';

      while (!stopped) {
        const { done, value } = await reader.read();
        if (done) break;
        buffer += decoder.decode(value, { stream: true }).replace(/\r\n/g, '\n');

        let boundary;
        while ((boundary = buffer.indexOf('\n\n')) !== -1) {
          const rawEvent = buffer.slice(0, boundary);
          buffer = buffer.slice(boundary + 2);
          parseSseFrame(rawEvent, onOrderEvent);
        }
      }
    } catch {
      if (stopped || controller.signal.aborted) return;
    }

    if (!stopped) {
      retryTimer = setTimeout(connect, 4000);
    }
  }

  connect();

  return () => {
    stopped = true;
    if (retryTimer) clearTimeout(retryTimer);
    controller.abort();
  };
}

function parseSseFrame(frame, onOrderEvent) {
  let eventName = 'message';
  const dataLines = [];

  for (const line of frame.split('\n')) {
    if (line.startsWith('event:')) {
      eventName = line.slice(6).trim();
    } else if (line.startsWith('data:')) {
      dataLines.push(line.slice(5).trim());
    }
  }

  if (eventName !== 'ORDER_CREATED' && eventName !== 'ORDER_UPDATED') return;
  if (dataLines.length === 0) return;

  try {
    const order = JSON.parse(dataLines.join('\n'));
    onOrderEvent(eventName, order);
  } catch {
    // Ignore malformed JSON frame
  }
}
