

import React from 'react';
import { Link } from 'react-router-dom';
import { useMarketplace } from '../hooks/useMarketplace';

const MarketplacePage = () => {
  const { items, loading, error } = useMarketplace();

  if (loading) return <div>Loading...</div>;
  if (error) return <div>Error: {error}</div>;

  return (
    <div>
      <h1>Marketplace</h1>
      <div className="marketplace-items">
        {items.map((item) => (
          <div key={item.id} className="item">
            <h2>{item.name}</h2>
            <p>Price: {item.price}</p>
            <button onClick={() => console.log('Buy', item)}>Buy</button>
          </div>
        ))}
      </div>
    </div>
  );
};

export default MarketplacePage;

