

import React, { useState } from 'react';

const BreedingForm = () => {
  const [parent1, setParent1] = useState('');
  const [parent2, setParent2] = useState('');
  const [breedType, setBreedType] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    // Submit breeding data to backend
    console.log('Breeding:', { parent1, parent2, breedType });
  };

  return (
    <form onSubmit={handleSubmit}>
      <div>
        <label>Parent 1</label>
        <select value={parent1} onChange={(e) => setParent1(e.target.value)}>
          <option value="">Select</option>
          <option value="creature1">Creature 1</option>
          <option value="creature2">Creature 2</option>
        </select>
      </div>
      <div>
        <label>Parent 2</label>
        <select value={parent2} onChange={(e) => setParent2(e.target.value)}>
          <option value="">Select</option>
          <option value="creature1">Creature 1</option>
          <option value="creature2">Creature 2</option>
        </select>
      </div>
      <div>
        <label>Breed Type</label>
        <select value={breedType} onChange={(e) => setBreedType(e.target.value)}>
          <option value="">Select</option>
          <option value="standard">Standard</option>
          <option value="special">Special</option>
        </select>
      </div>
      <button type="submit">Breeding</button>
    </form>
  );
};

export default BreedingForm;

