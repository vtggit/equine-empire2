
import React, { useState } from 'react';
import { useWalletConnect } from '@walletconnect/client';

const WalletConnect = () => {
  const [connected, setConnected] = useState(false);
  const { connect, disconnect } = useWalletConnect();

  const handleConnect = async () => {
    try {
      await connect();
      setConnected(true);
    } catch (error) {
      console.error('Failed to connect:', error);
    }
  };

  return (
    <div>
      {!connected ? (
        <button onClick={handleConnect}>Connect Wallet</button>
      ) : (
        <button onClick={disconnect}>Disconnect Wallet</button>
      )}
    </div>
  );
};

export default WalletConnect;
