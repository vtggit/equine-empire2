

import { check } from 'k6';

export default function () {
  // Make a request to the API endpoint
  const response = http.get('http://localhost:54258/api/leaderboard');
  
  // Check response status
  check(response, {
    'status is 200': (r) => r.status === 200,
  });
}

// Run the test with 100 virtual users for 1 minute
export const options = {
  vus: 100,
  duration: '1m',
};


