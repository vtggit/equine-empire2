

import React, { useState } from 'react';

const TrainingSessionForm = () => {
  const [duration, setDuration] = useState('');
  const [intensity, setIntensity] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    // Submit data to backend
    console.log('Training session:', { duration, intensity });
  };

  return (
    <form onSubmit={handleSubmit}>
      <div>
        <label>Duration (minutes)</label>
        <input
          type="number"
          value={duration}
          onChange={(e) => setDuration(e.target.value)}
        />
      </div>
      <div>
        <label>Intensity (1-10)</label>
        <input
          type="number"
          min="1"
          max="10"
          value={intensity}
          onChange={(e) => setIntensity(e.target.value)}
        />
      </div>
      <button type="submit">Start Training</button>
    </form>
  );
};

export default TrainingSessionForm;

