
import { useState, useEffect } from 'react';

export const useDataHook = <T,>(
  fetchData: () => Promise<T>,
  options?: { retry?: number; delay?: number }
) => {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<Error | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetch = async () => {
      try {
        setLoading(true);
        const result = await fetchData();
        setData(result);
        setError(null);
      } catch (err) {
        setError(err as Error);
      } finally {
        setLoading(false);
      }
    };

    fetch();
  }, [fetchData, options]);

  return { data, error, loading };
};
