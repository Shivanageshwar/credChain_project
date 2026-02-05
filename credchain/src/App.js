import { useState, useCallback, useEffect } from 'react';
import { BrowserProvider } from 'ethers';
import { Link2, Wallet, LogOut, Loader2, TrendingUp, Crown, Award, Shield, CheckCircle, XCircle, Sparkles, AlertCircle, ExternalLink } from 'lucide-react';
import './index.css';

// Wallet Hook
function useWallet() {
  const [address, setAddress] = useState(null);
  const [isConnecting, setIsConnecting] = useState(false);
  const [error, setError] = useState(null);

  const connect = useCallback(async () => {
    if (!window.ethereum) {
      setError("MetaMask is not installed");
      return;
    }
    setIsConnecting(true);
    setError(null);
    try {
      const provider = new BrowserProvider(window.ethereum);
      const accounts = await provider.send("eth_requestAccounts", []);
      if (accounts.length > 0) setAddress(accounts[0]);
    } catch (err) {
      setError(err.message || "Failed to connect");
    }
    setIsConnecting(false);
  }, []);

  const disconnect = useCallback(() => setAddress(null), []);

  useEffect(() => {
    if (!window.ethereum) return;
    const handler = (accounts) => accounts.length ? setAddress(accounts[0]) : disconnect();
    window.ethereum.on("accountsChanged", handler);
    return () => window.ethereum.removeListener("accountsChanged", handler);
  }, [disconnect]);

  return { address, isConnecting, error, connect, disconnect };
}

// Header Component
function Header() {
  return (
    <div style={{ textAlign: 'center' }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: '12px' }}>
        <div style={{ width: 40, height: 40, borderRadius: 12, background: 'linear-gradient(135deg, #0ea5e9, #06b6d4)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Link2 size={20} color="#0a1628" />
        </div>
        <h1 style={{ fontSize: '2rem', fontWeight: 'bold' }}>CredChain</h1>
      </div>
      <p style={{ color: '#64748b', marginTop: 8 }}>On-chain credibility powered by off-chain behavior</p>
    </div>
  );
}

// Wallet Button
function WalletButton({ address, isConnecting, onConnect, onDisconnect }) {
  const [hovered, setHovered] = useState(false);
  const formatAddr = (a) => `${a.slice(0,6)}...${a.slice(-4)}`;

  if (address) {
    return (
      <button className="wallet-pill" onClick={onDisconnect} onMouseEnter={() => setHovered(true)} onMouseLeave={() => setHovered(false)} style={{ cursor: 'pointer', color: hovered ? '#f87171' : '#f0f4f8' }}>
        {hovered ? <><LogOut size={16} /> Disconnect</> : <><span style={{ width: 8, height: 8, borderRadius: '50%', background: '#34d399', display: 'inline-block', marginRight: 8 }} />{formatAddr(address)}</>}
      </button>
    );
  }
  return (
    <button className="btn-primary" onClick={onConnect} disabled={isConnecting}>
      {isConnecting ? <><Loader2 size={16} className="spin" /> Connecting...</> : <><Wallet size={16} style={{ marginRight: 8 }} /> Connect Wallet</>}
    </button>
  );
}

// Credibility Score
function CredibilityScore({ score, maxScore = 1000 }) {
  const [display, setDisplay] = useState(0);
  useEffect(() => {
    let current = 0;
    const timer = setInterval(() => {
      current += score / 60;
      if (current >= score) { setDisplay(score); clearInterval(timer); }
      else setDisplay(Math.floor(current));
    }, 25);
    return () => clearInterval(timer);
  }, [score]);

  return (
    <div style={{ textAlign: 'center' }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8, color: '#64748b', marginBottom: 16 }}>
        <TrendingUp size={16} /> <span style={{ fontSize: 12, textTransform: 'uppercase', letterSpacing: 1 }}>Credibility Score</span>
      </div>
      <div><span style={{ fontSize: '4rem', fontWeight: 'bold', textShadow: '0 0 40px rgba(14,165,233,0.6)' }}>{display}</span><span style={{ color: '#64748b', marginLeft: 8 }}>/ {maxScore}</span></div>
      <div style={{ maxWidth: 200, margin: '16px auto', height: 8, background: '#1e3a4a', borderRadius: 9999, overflow: 'hidden' }}>
        <div style={{ height: '100%', width: `${(score/maxScore)*100}%`, background: 'linear-gradient(to right, #0ea5e9, #06b6d4)', borderRadius: 9999 }} />
      </div>
    </div>
  );
}

// Tier Badge
function TierBadge({ tier }) {
  const config = { bronze: { label: 'Bronze', Icon: Shield }, silver: { label: 'Silver', Icon: Award }, gold: { label: 'Gold', Icon: Crown } };
  const { label, Icon } = config[tier];
  return (
    <div style={{ textAlign: 'center' }}>
      <span style={{ fontSize: 12, color: '#64748b', textTransform: 'uppercase' }}>Credibility Tier</span>
      <div className={`tier-${tier}`} style={{ display: 'inline-flex', alignItems: 'center', gap: 12, padding: '12px 24px', borderRadius: 16, marginTop: 12 }}>
        <Icon size={20} /> <span style={{ fontWeight: 600, fontSize: 18 }}>{label}</span>
      </div>
    </div>
  );
}

// Rewards Badge
function RewardsBadge({ isEligible }) {
  return (
    <div style={{ textAlign: 'center' }}>
      <span style={{ fontSize: 12, color: '#64748b', textTransform: 'uppercase' }}>Rewards Status</span>
      <div className={isEligible ? 'status-eligible' : 'status-ineligible'} style={{ display: 'inline-flex', alignItems: 'center', gap: 12, padding: '12px 24px', borderRadius: 16, marginTop: 12 }}>
        {isEligible ? <><CheckCircle size={20} /> Eligible for Rewards</> : <><XCircle size={20} /> Not Eligible</>}
      </div>
    </div>
  );
}

// Mint Button
function MintButton({ hasNFT, onMint }) {
  const [minting, setMinting] = useState(false);
  const handleClick = async () => {
    setMinting(true);
    await onMint();
    setMinting(false);
  };
  return (
    <button className="btn-primary" onClick={handleClick} disabled={minting} style={{ width: '100%', maxWidth: 300, padding: '16px 24px', fontSize: 18 }}>
      {minting ? <><Loader2 size={20} className="spin" /> {hasNFT ? 'Updating...' : 'Minting...'}</> : <><Sparkles size={20} style={{ marginRight: 8 }} /> {hasNFT ? 'Update Credibility NFT' : 'Mint Credibility NFT'}</>}
    </button>
  );
}

// Main App
export default function App() {
  const { address, isConnecting, error, connect, disconnect } = useWallet();
  const userData = { credibilityScore: 847, tier: 'gold', isEligibleForRewards: true, hasNFT: true };
  const handleMint = async () => new Promise(r => setTimeout(r, 2000));

  return (
    <div style={{ minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 32 }}>
      <div className="glass-card" style={{ width: '100%', maxWidth: 500, padding: 40 }}>
        <Header />
        <div style={{ display: 'flex', justifyContent: 'center', margin: '24px 0' }}>
          <WalletButton address={address} isConnecting={isConnecting} onConnect={connect} onDisconnect={disconnect} />
        </div>
        {error && <div style={{ background: 'rgba(239,68,68,0.1)', border: '1px solid rgba(239,68,68,0.2)', color: '#f87171', padding: 12, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 8 }}><AlertCircle size={16} /> {error}</div>}
        {address ? (
          <div>
            <CredibilityScore score={userData.credibilityScore} />
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 24, margin: '32px 0' }}>
              <TierBadge tier={userData.tier} />
              <RewardsBadge isEligible={userData.isEligibleForRewards} />
            </div>
            <div style={{ display: 'flex', justifyContent: 'center' }}>
              <MintButton hasNFT={userData.hasNFT} onMint={handleMint} />
            </div>
          </div>
        ) : (
          <div style={{ textAlign: 'center', padding: '32px 0', color: '#64748b' }}>
            <p>Connect your wallet to view your credibility score</p>
          </div>
        )}
      </div>
    </div>
  );
}
